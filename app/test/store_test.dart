import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jalsaakshi/domain/intake.dart';
import 'package:jalsaakshi/domain/matcher.dart';
import 'package:jalsaakshi/domain/models.dart';
import 'package:jalsaakshi/storage/database.dart';
import 'package:jalsaakshi/storage/repository.dart';
import 'package:sqlite3/sqlite3.dart' as sq;

void main() {
  group('Stage 1 Store & Scenarios', () {
    late AppDatabase db;
    late JalRepository repo;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      repo = JalRepository(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('enforces 13-sample cap and unique bottle/label codes at DB level', () async {
      final twelve = List.generate(
        12,
        (i) => JobSheetRow(
          source: 'Site $i',
          bottleCode: 'B-${i + 1}',
          labelCode: 'S-${i + 100}',
        ),
      );
      final batchId = await repo.createBatch(
        name: 'Route 1',
        code: 'JS-001',
        rows: twelve,
      );

      await expectLater(
        () => repo.addSampleToBatch(
          batchId: batchId,
          row: const JobSheetRow(
            source: 'Site 13',
            bottleCode: 'B-13',
            labelCode: 'S-112',
          ),
        ),
        throwsA(isA<IntakeValidationException>()),
      );

      // Unique index on (batch_id, bottle_code)
      await expectLater(
        () => db.into(db.samples).insert(
              SamplesCompanion.insert(
                id: 'dup-1',
                batchId: batchId,
                sourceLabel: 'Dup',
                bottleCode: 'B-1',
                labelCode: 'S-999',
                position: 99,
              ),
            ),
        throwsException,
      );
    });

    test('expected pair is immutable after first capture', () async {
      final batchId = await repo.createBatch(
        name: 'Route 1',
        code: 'JS-001',
        rows: const [
          JobSheetRow(source: 'School tap', bottleCode: 'B-17', labelCode: 'S-101'),
        ],
      );
      final view = await repo.getBatchView(batchId);
      final sampleId = view!.samples.first.sample.id;

      await repo.recordCaptureAndCheck(
        batchId: batchId,
        sampleId: sampleId,
        phase: SamplePhase.collection,
        photoPath: 'mem://c1.jpg',
        photoSha256: 'abc',
        width: 720,
        height: 720,
        sharpness: 120,
        gateClass: GateClass.good,
        gateConfidence: 0.99,
        gateReason: 'ok',
        reading: const ReadingInput(
          bottleCode: 'B-17',
          labelCode: 'S-101',
          confidence: 0.95,
        ),
      );

      await expectLater(
        () => (db.update(db.samples)..where((t) => t.id.equals(sampleId)))
            .write(const SamplesCompanion(labelCode: Value('S-999'))),
        throwsException,
      );
    });

    test('migrates schema v1 to v2 on a populated database', () async {
      final raw = sq.sqlite3.openInMemory();
      raw.execute('''
        CREATE TABLE batches (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          code TEXT NOT NULL,
          protocol_id TEXT NOT NULL,
          created_at INTEGER NOT NULL,
          locked_at INTEGER,
          demo INTEGER NOT NULL DEFAULT 0,
          device_id TEXT NOT NULL
        );
        CREATE TABLE samples (
          id TEXT PRIMARY KEY,
          batch_id TEXT NOT NULL REFERENCES batches(id),
          source_label TEXT NOT NULL,
          bottle_code TEXT NOT NULL,
          label_code TEXT NOT NULL,
          position INTEGER NOT NULL,
          closed_at INTEGER,
          UNIQUE(batch_id, bottle_code),
          UNIQUE(batch_id, label_code)
        );
        CREATE TABLE captures (
          id TEXT PRIMARY KEY,
          sample_id TEXT NOT NULL REFERENCES samples(id),
          phase TEXT NOT NULL,
          photo_path TEXT NOT NULL,
          photo_sha256 TEXT NOT NULL,
          width INTEGER NOT NULL,
          height INTEGER NOT NULL,
          sharpness REAL NOT NULL,
          gate_class TEXT NOT NULL,
          gate_confidence REAL NOT NULL,
          taken_at INTEGER NOT NULL,
          superseded_by TEXT
        );
        CREATE TABLE readings (
          id TEXT PRIMARY KEY,
          capture_id TEXT NOT NULL REFERENCES captures(id),
          engine TEXT NOT NULL,
          engine_version TEXT NOT NULL,
          raw_text TEXT NOT NULL,
          bottle_code TEXT,
          label_code TEXT,
          confidence REAL NOT NULL,
          duration_ms INTEGER NOT NULL,
          error TEXT
        );
        CREATE TABLE checks (
          id TEXT PRIMARY KEY,
          sample_id TEXT NOT NULL REFERENCES samples(id),
          phase TEXT NOT NULL,
          expected_bottle TEXT NOT NULL,
          expected_label TEXT NOT NULL,
          seen_bottle TEXT,
          seen_label TEXT,
          result TEXT NOT NULL,
          reading_id TEXT NOT NULL REFERENCES readings(id),
          capture_id TEXT NOT NULL REFERENCES captures(id),
          rule_version TEXT NOT NULL,
          created_at INTEGER NOT NULL,
          superseded_by TEXT
        );
        CREATE TABLE decisions (
          id TEXT PRIMARY KEY,
          scope TEXT NOT NULL,
          batch_id TEXT NOT NULL REFERENCES batches(id),
          sample_id TEXT REFERENCES samples(id),
          kind TEXT NOT NULL,
          actor TEXT NOT NULL,
          reason TEXT NOT NULL,
          created_at INTEGER NOT NULL,
          supersedes_id TEXT
        );
        CREATE TABLE events (
          id TEXT PRIMARY KEY,
          batch_id TEXT NOT NULL REFERENCES batches(id),
          sample_id TEXT REFERENCES samples(id),
          kind TEXT NOT NULL,
          payload_json TEXT NOT NULL,
          at INTEGER NOT NULL,
          duration_ms INTEGER
        );
        PRAGMA user_version = 1;
        INSERT INTO batches (id, name, code, protocol_id, created_at, device_id)
        VALUES ('b1', 'Rampur', 'JS-001', 'two_code_handover', 1000, 'dev1');
        INSERT INTO samples (id, batch_id, source_label, bottle_code, label_code, position)
        VALUES ('s1', 'b1', 'School tap', 'B-17', 'S-101', 0);
      ''');

      final migratedDb = AppDatabase(NativeDatabase.opened(raw));
      final migratedRepo = JalRepository(migratedDb);
      final view = await migratedRepo.getBatchView('b1');
      expect(view, isNotNull);
      expect(view!.batch.name, 'Rampur');
      expect(view.batch.protocolVersion, 1);
      expect(view.samples.length, 1);
      expect(view.samples.first.sample.bottleCode, 'B-17');
      await migratedDb.close();
    });

    test('Scenario 1, 2, 3, 4: swap, glare/unreadable, cross-link, and genuine retake clearing conflict', () async {
      final batchId = await repo.createBatch(
        name: 'Rampur village',
        code: 'JS-001',
        rows: const [
          JobSheetRow(source: 'School tap', bottleCode: 'B-17', labelCode: 'S-101'),
          JobSheetRow(source: 'Handpump', bottleCode: 'B-18', labelCode: 'S-102'),
          JobSheetRow(source: 'Well', bottleCode: 'B-19', labelCode: 'S-103'),
        ],
      );
      var view = (await repo.getBatchView(batchId))!;
      final sA = view.samples[0].sample.id;
      final sB = view.samples[1].sample.id;
      final sC = view.samples[2].sample.id;

      // Collection matches for all three
      for (final s in view.samples) {
        await repo.recordCaptureAndCheck(
          batchId: batchId,
          sampleId: s.sample.id,
          phase: SamplePhase.collection,
          photoPath: 'mem://col_${s.sample.bottleCode}.jpg',
          photoSha256: 'hash_${s.sample.bottleCode}',
          width: 720,
          height: 720,
          sharpness: 100,
          gateClass: GateClass.good,
          gateConfidence: 0.98,
          gateReason: 'ok',
          reading: ReadingInput(
            bottleCode: s.sample.bottleCode,
            labelCode: s.sample.labelCode,
            confidence: 0.95,
          ),
        );
      }

      // Handover: C matches cleanly
      await repo.recordCaptureAndCheck(
        batchId: batchId,
        sampleId: sC,
        phase: SamplePhase.handover,
        photoPath: 'mem://hand_C.jpg',
        photoSha256: 'hash_hand_C',
        width: 720,
        height: 720,
        sharpness: 100,
        gateClass: GateClass.good,
        gateConfidence: 0.98,
        gateReason: 'ok',
        reading: const ReadingInput(
          bottleCode: 'B-19',
          labelCode: 'S-103',
          confidence: 0.95,
        ),
      );

      // Scenario 2: B gets glare rejection -> retake_needed, no comparison made
      final glareRes = await repo.recordCaptureAndCheck(
        batchId: batchId,
        sampleId: sB,
        phase: SamplePhase.handover,
        photoPath: 'mem://hand_B_glare.jpg',
        photoSha256: 'hash_glare',
        width: 720,
        height: 720,
        sharpness: 95,
        gateClass: GateClass.glare,
        gateConfidence: 0.91,
        gateReason: 'Glare over label. Move out of direct sun.',
      );
      expect(glareRes.checkId, isNull);
      view = (await repo.getBatchView(batchId))!;
      expect(view.samples[1].state, SampleState.retakeNeeded);

      // B retakes cleanly
      await repo.recordCaptureAndCheck(
        batchId: batchId,
        sampleId: sB,
        phase: SamplePhase.handover,
        photoPath: 'mem://hand_B_ok.jpg',
        photoSha256: 'hash_hand_B',
        width: 720,
        height: 720,
        sharpness: 110,
        gateClass: GateClass.good,
        gateConfidence: 0.98,
        gateReason: 'ok',
        reading: const ReadingInput(
          bottleCode: 'B-18',
          labelCode: 'S-102',
          confidence: 0.95,
        ),
      );

      // Scenario 3: A's handover photo shows C's label S-103
      final conflictRes = await repo.recordCaptureAndCheck(
        batchId: batchId,
        sampleId: sA,
        phase: SamplePhase.handover,
        photoPath: 'mem://hand_A_swap.jpg',
        photoSha256: 'hash_swap',
        width: 720,
        height: 720,
        sharpness: 110,
        gateClass: GateClass.good,
        gateConfidence: 0.98,
        gateReason: 'ok',
        reading: const ReadingInput(
          bottleCode: 'B-17',
          labelCode: 'S-103',
          confidence: 0.94,
        ),
      );
      expect(conflictRes.outcome, MatchOutcome.conflict);

      view = (await repo.getBatchView(batchId))!;
      expect(view.samples[0].state, SampleState.conflict);
      expect(view.samples[2].state, SampleState.handoverMatched);
      expect(view.samples[2].crossLinks.length, 1);
      expect(view.samples[2].crossLinks.first['checkId'], conflictRes.checkId);
      expect(view.openConflicts, 1);
      expect(view.canAccept, isFalse);
      expect(view.state, BatchState.needsAttention);

      // Scenario 4: Genuine retake on A settles conflict, Accept becomes available,
      // old conflict remains in audit trail marked superseded.
      await repo.recordCaptureAndCheck(
        batchId: batchId,
        sampleId: sA,
        phase: SamplePhase.handover,
        photoPath: 'mem://hand_A_fixed.jpg',
        photoSha256: 'hash_fixed',
        width: 720,
        height: 720,
        sharpness: 120,
        gateClass: GateClass.good,
        gateConfidence: 0.99,
        gateReason: 'ok',
        reading: const ReadingInput(
          bottleCode: 'B-17',
          labelCode: 'S-101',
          confidence: 0.97,
        ),
      );

      view = (await repo.getBatchView(batchId))!;
      expect(view.samples[0].state, SampleState.handoverMatched);
      expect(view.openConflicts, 0);
      expect(view.canAccept, isTrue);
      expect(view.state, BatchState.ready);
      final conflictChecks = view.samples[0].checks
          .where((c) => c.result == CheckResult.conflict.wire)
          .toList();
      expect(conflictChecks.length, 1);
      expect(conflictChecks.first.supersededBy, isNotNull);
    });
  });
}
