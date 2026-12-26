import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jalsaakshi/domain/intake.dart';
import 'package:jalsaakshi/domain/matcher.dart';
import 'package:jalsaakshi/domain/models.dart';
import 'package:jalsaakshi/main.dart';
import 'package:jalsaakshi/platform/alert_port.dart';
import 'package:jalsaakshi/storage/database.dart';
import 'package:jalsaakshi/storage/photo_store.dart';
import 'package:jalsaakshi/ui/app_controller.dart';
import 'package:jalsaakshi/ui/capture_screen.dart';
import 'package:jalsaakshi/ui/review_screen.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late AppController controller;

  setUpAll(() async {
    db = AppDatabase(NativeDatabase.memory());
    controller = AppController.createDefault(
      db: db,
      photoStore: MemoryPhotoStore(),
      alerts: NoopAlertPort(),
    );
    await controller.init();
  });

  tearDownAll(() async {
    await controller.repository.close();
    await db.close();
  });

  testWidgets('Home shows seeded batches and persistent conflict banner',
      (WidgetTester tester) async {
    await tester.pumpWidget(JalSaakshiApp(controller: controller));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 150)),
    );
    await tester.pump();

    expect(
      find.textContaining('need supervisor attention'),
      findsOneWidget,
    );
    expect(find.text('Kalyanpur ward'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pump();
    expect(find.text('Rampur village'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
  });

  testWidgets(
      'Collection requires a bottle code in the field note',
      (WidgetTester tester) async {
    final batch = (await tester.runAsync(() async {
      final id = await controller.repository.createBatch(
        name: 'Test route',
        code: 'JS-041',
        rows: const [
          JobSheetRow(source: 'School tap', bottleCode: 'B-42', labelCode: 'S-1'),
        ],
      );
      return controller.repository.getBatchView(id);
    }))!;

    await tester.pumpWidget(MaterialApp(
      home: CaptureScreen(
        controller: controller,
        batchId: batch.batch.id,
        sampleId: batch.samples.single.sample.id,
      ),
    ));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 150)),
    );
    await tester.pump();

    final input = find.byType(TextField);
    final confirm = find.text('Read back & confirm');
    expect(find.text('Use demo voice note'), findsNothing);
    await tester.ensureVisible(input);
    await tester.enterText(input, 'School tap');
    await tester.ensureVisible(confirm);
    await tester.tap(confirm);
    await tester.pump();
    expect(
      find.text('Enter the B-code printed on the bottle before confirming.'),
      findsOneWidget,
    );
    expect(find.text('Use camera'), findsNothing);

    await tester.ensureVisible(input);
    await tester.enterText(input, 'School tap, B-42');
    await tester.ensureVisible(confirm);
    await tester.runAsync(() async {
      await tester.tap(confirm);
      await Future<void>.delayed(const Duration(milliseconds: 150));
    });
    await tester.pump();
    expect(find.text('Use camera'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
      'Accept button is disabled while open conflict exists, enabled once superseded',
      (WidgetTester tester) async {
    final batches = await tester.runAsync(
      () => controller.repository.listBatchViews(),
    );
    final kalyanpurId =
        batches!.firstWhere((b) => b.batch.name == 'Kalyanpur ward').batch.id;

    await tester.pumpWidget(
      MaterialApp(
        home: ReviewScreen(
          controller: controller,
          batchId: kalyanpurId,
        ),
      ),
    );
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 150)),
    );
    await tester.pump();

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pump();
    final acceptFinder =
        find.widgetWithText(FilledButton, 'Accept documentation');
    expect(acceptFinder, findsOneWidget);
    expect(tester.widget<FilledButton>(acceptFinder).onPressed, isNull);

    // Re-open each sample in the locked batch and rescan with matching codes
    await tester.runAsync(() async {
      final kalyanpur = (await controller.repository.getBatchView(kalyanpurId))!;
      for (final s in kalyanpur.samples) {
        await controller.repository.recordDecision(
          scope: DecisionScope.sample,
          batchId: kalyanpurId,
          sampleId: s.sample.id,
          kind: DecisionKind.reopen,
          actor: 'Dr. Rao',
          reason: 'Rescan swapped bottle',
        );
        await controller.repository.recordCaptureAndCheck(
          batchId: kalyanpurId,
          sampleId: s.sample.id,
          phase: SamplePhase.handover,
          photoPath: 'mem://fixed_${s.sample.id}.jpg',
          photoSha256: 'hash_${s.sample.id}',
          width: 720,
          height: 720,
          sharpness: 120,
          gateClass: GateClass.good,
          gateConfidence: 0.99,
          gateReason: 'ok',
          reading: ReadingInput(
            bottleCode: s.sample.bottleCode,
            labelCode: s.sample.labelCode,
            confidence: 0.98,
          ),
        );
      }
      await Future<void>.delayed(const Duration(milliseconds: 150));
    });
    await tester.pump();

    expect(tester.widget<FilledButton>(acceptFinder).onPressed, isNotNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
  });
}
