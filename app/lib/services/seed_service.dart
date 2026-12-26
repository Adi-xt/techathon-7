import '../domain/intake.dart';
import '../domain/matcher.dart';
import '../domain/models.dart';
import '../platform/camera_port.dart';
import '../storage/photo_store.dart';
import '../storage/repository.dart';

/// Seeds the three illustrative demo batches (Rampur village, Devgarh school,
/// Kalyanpur ward) with synthetic bottle images if the database is empty.
class SeedService {
  const SeedService({
    required this.repository,
    required this.photoStore,
  });

  final JalRepository repository;
  final PhotoStore photoStore;

  Future<void> seedIfEmpty() async {
    final existing = await repository.listBatchViews();
    if (existing.isNotEmpty) return;

    // 1. Rampur village: collected, ready for handover
    await _seedBatch(
      name: 'Rampur village',
      code: 'JS-001',
      rows: const [
        JobSheetRow(source: 'School tap', bottleCode: 'B-17', labelCode: 'S-101'),
        JobSheetRow(
            source: 'Village handpump', bottleCode: 'B-18', labelCode: 'S-102'),
      ],
      collectAll: true,
      swapSecondAtHandover: false,
    );

    // 2. Devgarh school: first sample collected, two pending
    await _seedBatch(
      name: 'Devgarh school',
      code: 'JS-002',
      rows: const [
        JobSheetRow(source: 'Main tap', bottleCode: 'B-27', labelCode: 'S-111'),
        JobSheetRow(
            source: 'Kitchen tap', bottleCode: 'B-28', labelCode: 'S-112'),
        JobSheetRow(
            source: 'Playground tap', bottleCode: 'B-29', labelCode: 'S-113'),
      ],
      collectAll: false,
      swapSecondAtHandover: false,
    );

    // 3. Kalyanpur ward: locked with a handover swap conflict
    await _seedBatch(
      name: 'Kalyanpur ward',
      code: 'JS-003',
      rows: const [
        JobSheetRow(source: 'School tap', bottleCode: 'B-37', labelCode: 'S-121'),
        JobSheetRow(
            source: 'Village handpump', bottleCode: 'B-38', labelCode: 'S-122'),
      ],
      collectAll: true,
      swapSecondAtHandover: true,
    );
  }

  Future<void> _seedBatch({
    required String name,
    required String code,
    required List<JobSheetRow> rows,
    required bool collectAll,
    required bool swapSecondAtHandover,
  }) async {
    final batchId = await repository.createBatch(
      name: name,
      code: code,
      rows: rows,
      demo: true,
      actor: 'Meena Sharma',
    );
    final view = (await repository.getBatchView(batchId))!;

    for (var i = 0; i < view.samples.length; i++) {
      if (!collectAll && i > 0) continue;
      final s = view.samples[i].sample;

      await repository.recordFieldNote(
        batchId: batchId,
        sampleId: s.id,
        note: '${s.sourceLabel}, bottle ${s.bottleCode}',
        confirmed: true,
      );

      final colBytes = DemoBottleGenerator.generate(
        bottleCode: s.bottleCode,
        labelCode: s.labelCode,
      );
      final colPath =
          await photoStore.savePhoto('seed_col_${s.id}', colBytes);
      await repository.recordCaptureAndCheck(
        batchId: batchId,
        sampleId: s.id,
        phase: SamplePhase.collection,
        photoPath: colPath,
        photoSha256: photoStore.computeSha256(colBytes),
        width: 720,
        height: 720,
        sharpness: 120,
        gateClass: GateClass.good,
        gateConfidence: 0.96,
        gateReason: 'Both labels sharp and legible.',
        reading: ReadingInput(
          bottleCode: s.bottleCode,
          labelCode: s.labelCode,
          confidence: 0.96,
        ),
        engine: 'demo_reader',
      );

      if (swapSecondAtHandover) {
        final swappedLabel =
            view.samples[1 - i].sample.labelCode;
        final handBytes = DemoBottleGenerator.generate(
          bottleCode: s.bottleCode,
          labelCode: swappedLabel,
        );
        final handPath =
            await photoStore.savePhoto('seed_hand_${s.id}', handBytes);
        await repository.recordCaptureAndCheck(
          batchId: batchId,
          sampleId: s.id,
          phase: SamplePhase.handover,
          photoPath: handPath,
          photoSha256: photoStore.computeSha256(handBytes),
          width: 720,
          height: 720,
          sharpness: 120,
          gateClass: GateClass.good,
          gateConfidence: 0.96,
          gateReason: 'Both labels sharp and legible.',
          reading: ReadingInput(
            bottleCode: s.bottleCode,
            labelCode: swappedLabel,
            confidence: 0.96,
          ),
          engine: 'demo_reader',
        );
      }
    }

    if (swapSecondAtHandover) {
      await repository.lockBatchForReview(
        batchId: batchId,
        actor: 'Meena Sharma',
      );
    }
  }
}
