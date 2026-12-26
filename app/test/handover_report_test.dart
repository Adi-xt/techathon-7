import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jalsaakshi/domain/intake.dart';
import 'package:jalsaakshi/domain/matcher.dart';
import 'package:jalsaakshi/domain/models.dart';
import 'package:jalsaakshi/platform/camera_port.dart';
import 'package:jalsaakshi/platform/gate_port.dart';
import 'package:jalsaakshi/platform/reader_port.dart';
import 'package:jalsaakshi/services/capture_pipeline.dart';
import 'package:jalsaakshi/services/handover_service.dart';
import 'package:jalsaakshi/services/report_service.dart';
import 'package:jalsaakshi/storage/database.dart';
import 'package:jalsaakshi/storage/photo_store.dart';
import 'package:jalsaakshi/storage/repository.dart';

void main() {
  group('Stage 3, 5, 7: Pipeline, Scoped Re-open, Handover & PDF Report', () {
    test('end-to-end capture pipeline, export/import round-trip, tamper check, and deterministic PDF', () async {
      final db1 = AppDatabase(NativeDatabase.memory());
      final repo1 = JalRepository(db1);
      final store1 = MemoryPhotoStore();
      final pipeline = CapturePipeline(
        repository: repo1,
        photoStore: store1,
        gate: const LocalPhotoGate(),
        reader: CompositeCodeReader(),
      );

      final batchId = await repo1.createBatch(
        name: 'Kaveri route',
        code: 'JS-010',
        rows: const [
          JobSheetRow(source: 'School tap', bottleCode: 'B-17', labelCode: 'S-101'),
          JobSheetRow(source: 'Well', bottleCode: 'B-18', labelCode: 'S-102'),
        ],
      );
      var view = (await repo1.getBatchView(batchId))!;
      final s1 = view.samples[0].sample.id;

      // Blurry photo is rejected by gate
      final blurRes = await pipeline.processPhoto(
        batchId: batchId,
        sampleId: s1,
        phase: SamplePhase.collection,
        photoBytes: DemoBottleGenerator.generate(
          bottleCode: 'B-17',
          labelCode: 'S-101',
          blurry: true,
        ),
      );
      expect(blurRes.gateResult.gateClass, GateClass.blurry);

      // Good collection + handover photos for both
      for (final s in view.samples) {
        final col = await pipeline.processPhoto(
          batchId: batchId,
          sampleId: s.sample.id,
          phase: SamplePhase.collection,
          photoBytes: DemoBottleGenerator.generate(
            bottleCode: s.sample.bottleCode,
            labelCode: s.sample.labelCode,
          ),
        );
        expect(col.matchOutcome, MatchOutcome.match);

        final hand = await pipeline.processPhoto(
          batchId: batchId,
          sampleId: s.sample.id,
          phase: SamplePhase.handover,
          photoBytes: DemoBottleGenerator.generate(
            bottleCode: s.sample.bottleCode,
            labelCode: s.sample.labelCode,
          ),
        );
        expect(hand.matchOutcome, MatchOutcome.match);
      }

      // Deterministic PDF report
      view = (await repo1.getBatchView(batchId))!;
      final reportSvc = ReportService(photoStore: store1);
      final pdf1 = await reportSvc.generateBatchReport(view);
      final pdf2 = await reportSvc.generateBatchReport(view);
      expect(pdf1.pageCount, pdf2.pageCount);
      expect(pdf1.orderedHashes, pdf2.orderedHashes);
      expect(pdf1.orderedHashes.length, 5); // 1 blurry + 2 col + 2 hand

      // Export & import on a clean device
      final handover1 = HandoverService(
        db: db1,
        repository: repo1,
        photoStore: store1,
      );
      final exportedJson = await handover1.exportBatchJson(batchId);

      final db2 = AppDatabase(NativeDatabase.memory());
      final repo2 = JalRepository(db2);
      final store2 = MemoryPhotoStore();
      final handover2 = HandoverService(
        db: db2,
        repository: repo2,
        photoStore: store2,
      );
      final importedId = await handover2.importBatchJson(exportedJson);
      final importedView = (await repo2.getBatchView(importedId))!;
      expect(importedView.state, view.state);
      expect(
        importedView.samples.map((s) => s.state).toList(),
        view.samples.map((s) => s.state).toList(),
      );

      // Tamper check: flip one byte in first photo
      final tamperedMap = jsonDecode(exportedJson) as Map<String, dynamic>;
      final photos = (tamperedMap['photos'] as List<dynamic>);
      final firstPhoto = photos.first as Map<String, dynamic>;
      final origBytes = base64Decode(firstPhoto['base64'] as String);
      origBytes[0] = origBytes[0] ^ 0xFF;
      firstPhoto['base64'] = base64Encode(origBytes);

      final db3 = AppDatabase(NativeDatabase.memory());
      final handover3 = HandoverService(
        db: db3,
        repository: JalRepository(db3),
        photoStore: MemoryPhotoStore(),
      );
      await expectLater(
        () => handover3.importBatchJson(jsonEncode(tamperedMap)),
        throwsA(isA<TamperedCaseFileException>()),
      );

      // Scoped re-opening on db1: lock, decide sample 1, re-open sample 1
      await repo1.lockBatchForReview(batchId: batchId, actor: 'Meena');
      await repo1.recordDecision(
        scope: DecisionScope.sample,
        batchId: batchId,
        sampleId: s1,
        kind: DecisionKind.escalate,
        actor: 'Dr. Rao',
        reason: 'Check seal',
      );
      view = (await repo1.getBatchView(batchId))!;
      expect(view.samples[0].state, SampleState.resolved);
      expect(view.samples[1].state, SampleState.handoverMatched);

      final priorDecId = view.samples[0].decisions.last.id;
      await repo1.recordDecision(
        scope: DecisionScope.sample,
        batchId: batchId,
        sampleId: s1,
        kind: DecisionKind.reopen,
        actor: 'Dr. Rao',
        reason: 'Retake handover',
        supersedesId: priorDecId,
      );
      // Sample 2 is untouched!
      view = (await repo1.getBatchView(batchId))!;
      expect(view.samples[1].state, SampleState.handoverMatched);

      await db1.close();
      await db2.close();
      await db3.close();
    });
  });
}
