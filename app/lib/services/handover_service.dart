import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';

import '../storage/database.dart';
import '../storage/photo_store.dart';
import '../storage/repository.dart';

class TamperedCaseFileException implements Exception {
  const TamperedCaseFileException(this.message, {this.fileName});
  final String message;
  final String? fileName;

  @override
  String toString() => message;
}

/// Module 7: Case file export with SHA-256 hashes and tamper-checked import (§7).
class HandoverService {
  const HandoverService({
    required this.db,
    required this.repository,
    required this.photoStore,
  });

  final AppDatabase db;
  final JalRepository repository;
  final PhotoStore photoStore;

  static const int currentSchemaVersion = 1;

  Future<String> exportBatchJson(String batchId) async {
    final view = await repository.getBatchView(batchId);
    if (view == null) {
      throw StateError('Batch $batchId not found.');
    }

    final photos = <Map<String, dynamic>>[];
    final allCaptures = view.samples.expand((s) => s.captures).toList();
    for (final cap in allCaptures) {
      final bytes = await photoStore.loadPhoto(cap.photoPath);
      photos.add({
        'captureId': cap.id,
        'photoPath': cap.photoPath,
        'sha256': cap.photoSha256,
        'base64': bytes != null ? base64Encode(bytes) : '',
      });
    }

    final payload = {
      'schemaVersion': currentSchemaVersion,
      'exportedAt': DateTime.now().millisecondsSinceEpoch,
      'batch': {
        'id': view.batch.id,
        'name': view.batch.name,
        'code': view.batch.code,
        'protocolId': view.batch.protocolId,
        'protocolVersion': view.batch.protocolVersion,
        'createdAt': view.batch.createdAt,
        'lockedAt': view.batch.lockedAt,
        'demo': view.batch.demo,
        'deviceId': view.batch.deviceId,
      },
      'samples': view.samples
          .map((s) => {
                'id': s.sample.id,
                'batchId': s.sample.batchId,
                'sourceLabel': s.sample.sourceLabel,
                'bottleCode': s.sample.bottleCode,
                'labelCode': s.sample.labelCode,
                'position': s.sample.position,
                'closedAt': s.sample.closedAt,
              })
          .toList(),
      'captures': allCaptures
          .map((c) => {
                'id': c.id,
                'sampleId': c.sampleId,
                'phase': c.phase,
                'photoPath': c.photoPath,
                'photoSha256': c.photoSha256,
                'width': c.width,
                'height': c.height,
                'sharpness': c.sharpness,
                'gateClass': c.gateClass,
                'gateConfidence': c.gateConfidence,
                'gateReason': c.gateReason,
                'takenAt': c.takenAt,
                'supersededBy': c.supersededBy,
              })
          .toList(),
      'readings': view.samples
          .expand((s) => s.readings)
          .map((r) => {
                'id': r.id,
                'captureId': r.captureId,
                'engine': r.engine,
                'engineVersion': r.engineVersion,
                'rawText': r.rawText,
                'bottleCode': r.bottleCode,
                'labelCode': r.labelCode,
                'confidence': r.confidence,
                'durationMs': r.durationMs,
                'error': r.error,
              })
          .toList(),
      'checks': view.samples
          .expand((s) => s.checks)
          .map((k) => {
                'id': k.id,
                'sampleId': k.sampleId,
                'phase': k.phase,
                'expectedBottle': k.expectedBottle,
                'expectedLabel': k.expectedLabel,
                'seenBottle': k.seenBottle,
                'seenLabel': k.seenLabel,
                'result': k.result,
                'readingId': k.readingId,
                'captureId': k.captureId,
                'ruleVersion': k.ruleVersion,
                'createdAt': k.createdAt,
                'supersededBy': k.supersededBy,
              })
          .toList(),
      'decisions': [
        ...view.batchDecisions,
        ...view.samples.expand((s) => s.decisions),
      ]
          .map((d) => {
                'id': d.id,
                'scope': d.scope,
                'batchId': d.batchId,
                'sampleId': d.sampleId,
                'kind': d.kind,
                'actor': d.actor,
                'reason': d.reason,
                'createdAt': d.createdAt,
                'supersedesId': d.supersedesId,
              })
          .toList(),
      'events': view.events
          .map((e) => {
                'id': e.id,
                'batchId': e.batchId,
                'sampleId': e.sampleId,
                'kind': e.kind,
                'payloadJson': e.payloadJson,
                'at': e.at,
                'durationMs': e.durationMs,
              })
          .toList(),
      'photos': photos,
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Imports a case file JSON, verifying every photo's SHA-256 before writing.
  Future<String> importBatchJson(String rawJson) async {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw const TamperedCaseFileException('Invalid case file JSON.');
    }
    final version = decoded['schemaVersion'] as int?;
    if (version == null || version > currentSchemaVersion) {
      throw TamperedCaseFileException(
        'Unsupported case file schema version: $version',
      );
    }

    final photosList = (decoded['photos'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();
    final verifiedPhotos = <String, Uint8List>{};
    for (final p in photosList) {
      final capId = p['captureId'] as String;
      final path = p['photoPath'] as String? ?? capId;
      final expectedSha = p['sha256'] as String;
      final b64 = p['base64'] as String? ?? '';
      if (b64.isEmpty) {
        throw TamperedCaseFileException(
          'Missing photo bytes for $path',
          fileName: path,
        );
      }
      final bytes = base64Decode(b64);
      final actualSha = sha256.convert(bytes).toString();
      if (actualSha != expectedSha) {
        throw TamperedCaseFileException(
          'Hash mismatch on photo $path (expected $expectedSha, got $actualSha). Import aborted.',
          fileName: path,
        );
      }
      verifiedPhotos[capId] = bytes;
    }

    final batchJson = decoded['batch'] as Map<String, dynamic>;
    final batchId = batchJson['id'] as String;

    // Save verified photos into local PhotoStore
    final savedPaths = <String, String>{};
    for (final entry in verifiedPhotos.entries) {
      savedPaths[entry.key] =
          await photoStore.savePhoto('imp_${entry.key}', entry.value);
    }

    await db.transaction(() async {
      final existing = await (db.select(db.batches)
            ..where((t) => t.id.equals(batchId)))
          .getSingleOrNull();
      if (existing != null) {
        throw TamperedCaseFileException(
          'Batch ${batchJson['code']} already exists on this device.',
        );
      }

      await db.into(db.batches).insert(
            BatchesCompanion.insert(
              id: batchId,
              name: batchJson['name'] as String,
              code: batchJson['code'] as String,
              protocolId: batchJson['protocolId'] as String,
              protocolVersion:
                  Value(batchJson['protocolVersion'] as int? ?? 1),
              createdAt: batchJson['createdAt'] as int,
              lockedAt: Value(batchJson['lockedAt'] as int?),
              demo: Value(batchJson['demo'] as bool? ?? false),
              deviceId: batchJson['deviceId'] as String,
            ),
          );

      for (final s
          in (decoded['samples'] as List<dynamic>).cast<Map<String, dynamic>>()) {
        await db.into(db.samples).insert(
              SamplesCompanion.insert(
                id: s['id'] as String,
                batchId: s['batchId'] as String,
                sourceLabel: s['sourceLabel'] as String,
                bottleCode: s['bottleCode'] as String,
                labelCode: s['labelCode'] as String,
                position: s['position'] as int,
                closedAt: Value(s['closedAt'] as int?),
              ),
            );
      }

      for (final c
          in (decoded['captures'] as List<dynamic>).cast<Map<String, dynamic>>()) {
        final cid = c['id'] as String;
        await db.into(db.captures).insert(
              CapturesCompanion.insert(
                id: cid,
                sampleId: c['sampleId'] as String,
                phase: c['phase'] as String,
                photoPath: savedPaths[cid] ?? c['photoPath'] as String,
                photoSha256: c['photoSha256'] as String,
                width: c['width'] as int,
                height: c['height'] as int,
                sharpness: (c['sharpness'] as num).toDouble(),
                gateClass: c['gateClass'] as String,
                gateConfidence: (c['gateConfidence'] as num).toDouble(),
                gateReason: Value(c['gateReason'] as String? ?? ''),
                takenAt: c['takenAt'] as int,
                supersededBy: Value(c['supersededBy'] as String?),
              ),
            );
      }

      for (final r
          in (decoded['readings'] as List<dynamic>).cast<Map<String, dynamic>>()) {
        await db.into(db.readings).insert(
              ReadingsCompanion.insert(
                id: r['id'] as String,
                captureId: r['captureId'] as String,
                engine: r['engine'] as String,
                engineVersion: r['engineVersion'] as String,
                rawText: r['rawText'] as String,
                bottleCode: Value(r['bottleCode'] as String?),
                labelCode: Value(r['labelCode'] as String?),
                confidence: (r['confidence'] as num).toDouble(),
                durationMs: r['durationMs'] as int,
                error: Value(r['error'] as String?),
              ),
            );
      }

      for (final k
          in (decoded['checks'] as List<dynamic>).cast<Map<String, dynamic>>()) {
        await db.into(db.checks).insert(
              ChecksCompanion.insert(
                id: k['id'] as String,
                sampleId: k['sampleId'] as String,
                phase: k['phase'] as String,
                expectedBottle: k['expectedBottle'] as String,
                expectedLabel: k['expectedLabel'] as String,
                seenBottle: Value(k['seenBottle'] as String?),
                seenLabel: Value(k['seenLabel'] as String?),
                result: k['result'] as String,
                readingId: k['readingId'] as String,
                captureId: k['captureId'] as String,
                ruleVersion: k['ruleVersion'] as String,
                createdAt: k['createdAt'] as int,
                supersededBy: Value(k['supersededBy'] as String?),
              ),
            );
      }

      for (final d
          in (decoded['decisions'] as List<dynamic>).cast<Map<String, dynamic>>()) {
        await db.into(db.decisions).insert(
              DecisionsCompanion.insert(
                id: d['id'] as String,
                scope: d['scope'] as String,
                batchId: d['batchId'] as String,
                sampleId: Value(d['sampleId'] as String?),
                kind: d['kind'] as String,
                actor: d['actor'] as String,
                reason: d['reason'] as String,
                createdAt: d['createdAt'] as int,
                supersedesId: Value(d['supersedesId'] as String?),
              ),
            );
      }

      for (final e
          in (decoded['events'] as List<dynamic>).cast<Map<String, dynamic>>()) {
        await db.into(db.events).insert(
              EventsCompanion.insert(
                id: e['id'] as String,
                batchId: e['batchId'] as String,
                sampleId: Value(e['sampleId'] as String?),
                kind: e['kind'] as String,
                payloadJson: e['payloadJson'] as String,
                at: e['at'] as int,
                durationMs: Value(e['durationMs'] as int?),
              ),
            );
      }
    });

    return batchId;
  }
}
