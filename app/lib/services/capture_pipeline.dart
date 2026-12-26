import 'dart:typed_data';

import '../domain/matcher.dart';
import '../domain/models.dart';
import '../storage/photo_store.dart';
import '../storage/repository.dart';
import '../platform/gate_port.dart';
import '../platform/reader_port.dart';

class CaptureOutcome {
  const CaptureOutcome({
    required this.captureId,
    required this.gateResult,
    this.readResult,
    this.matchOutcome,
    this.checkId,
    required this.photoPath,
    required this.photoSha256,
  });

  final String captureId;
  final GateResult gateResult;
  final CodeReadResult? readResult;
  final MatchOutcome? matchOutcome;
  final String? checkId;
  final String photoPath;
  final String photoSha256;
}

/// Orchestrates Capture -> PhotoStore -> Gate -> Reader (+ 1 high-res retry) -> Matcher -> Store.
class CapturePipeline {
  const CapturePipeline({
    required this.repository,
    required this.photoStore,
    required this.gate,
    required this.reader,
    this.minConfidence = 0.70,
  });

  final JalRepository repository;
  final PhotoStore photoStore;
  final PhotoGatePort gate;
  final CodeReaderPort reader;
  final double minConfidence;

  Future<CaptureOutcome> processPhoto({
    required String batchId,
    required String sampleId,
    required SamplePhase phase,
    required Uint8List photoBytes,
  }) async {
    final captureToken = repository.nextId();
    final photoPath = await photoStore.savePhoto(captureToken, photoBytes);
    final sha = photoStore.computeSha256(photoBytes);

    final gateResult = await gate.evaluate(photoBytes);
    if (gateResult.gateClass != GateClass.good) {
      final stored = await repository.recordCaptureAndCheck(
        batchId: batchId,
        sampleId: sampleId,
        phase: phase,
        photoPath: photoPath,
        photoSha256: sha,
        width: gateResult.width,
        height: gateResult.height,
        sharpness: gateResult.sharpness,
        gateClass: gateResult.gateClass,
        gateConfidence: gateResult.confidence,
        gateReason: gateResult.reason,
      );
      return CaptureOutcome(
        captureId: stored.captureId,
        gateResult: gateResult,
        photoPath: photoPath,
        photoSha256: sha,
      );
    }

    var readResult = await reader.readCodes(photoBytes);
    // §9: On a low-confidence read, re-read once at higher resolution before giving up.
    if (readResult.error == null && readResult.confidence < minConfidence) {
      final retry = await reader.readCodes(photoBytes, highResRetry: true);
      if (retry.confidence > readResult.confidence) {
        readResult = retry;
      }
    }

    final stored = await repository.recordCaptureAndCheck(
      batchId: batchId,
      sampleId: sampleId,
      phase: phase,
      photoPath: photoPath,
      photoSha256: sha,
      width: gateResult.width,
      height: gateResult.height,
      sharpness: gateResult.sharpness,
      gateClass: gateResult.gateClass,
      gateConfidence: gateResult.confidence,
      gateReason: gateResult.reason,
      reading: ReadingInput(
        bottleCode: readResult.bottleCode,
        labelCode: readResult.labelCode,
        confidence: readResult.confidence,
        error: readResult.error,
      ),
      engine: readResult.engine,
      engineVersion: readResult.engineVersion,
      rawText: readResult.rawText,
      readingDurationMs: readResult.durationMs,
      minConfidence: minConfidence,
    );

    return CaptureOutcome(
      captureId: stored.captureId,
      gateResult: gateResult,
      readResult: readResult,
      matchOutcome: stored.outcome,
      checkId: stored.checkId,
      photoPath: photoPath,
      photoSha256: sha,
    );
  }
}
