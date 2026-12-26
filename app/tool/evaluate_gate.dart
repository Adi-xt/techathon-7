import 'dart:io';

import 'package:jalsaakshi/domain/models.dart';
import 'package:jalsaakshi/platform/trained_gate.dart';

/// Evaluates [TrainedPhotoGate] (`PhotoGateMLP-v1`) over the held-out
/// multi-lighting bottle photo folder `tool/ml/heldout_gate/` (bottles B-50..B-69)
/// and writes `assets/gate-report.txt`.
Future<void> main() async {
  final modelJson = await File('assets/models/photo_gate_model.json').readAsString();
  final gate = TrainedPhotoGate()..loadFromJsonString(modelJson);

  final classes = GateClass.values;
  final matrix = {
    for (final actual in classes)
      actual: {for (final pred in classes) pred: 0},
  };

  var total = 0;
  var falseAccepts = 0;

  for (final actual in classes) {
    final dir = Directory('tool/ml/heldout_gate/${actual.wire}');
    if (!await dir.exists()) {
      stderr.writeln('Missing heldout folder: ${dir.path}. Run python3 tool/ml/train_gate.py first.');
      exit(1);
    }
    final files = dir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.jpg'))
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path));

    for (final file in files) {
      final bytes = await file.readAsBytes();
      final result = await gate.evaluate(bytes);
      matrix[actual]![result.gateClass] =
          matrix[actual]![result.gateClass]! + 1;
      total++;
      if (actual != GateClass.good && result.gateClass == GateClass.good) {
        falseAccepts++;
      }
    }
  }

  final correct = classes.fold<int>(
    0,
    (sum, c) => sum + matrix[c]![c]!,
  );
  final accPct = total == 0 ? '0.0' : (correct / total * 100).toStringAsFixed(1);
  final faPct = total == 0 ? '0.0' : (falseAccepts / total * 100).toStringAsFixed(1);

  final buf = StringBuffer()
    ..writeln('JalSaakshi Photo Gate Evaluation Report')
    ..writeln('Model: ${gate.modelName} (16-feature 32x16 ReLU MLP, threshold 0.80)')
    ..writeln('Held-out fixtures: 25 Wikimedia bottle photos with composited labels and simulated defects (100 images).')
    ..writeln('Total photos: $total | Overall accuracy: $correct/$total ($accPct%)')
    ..writeln('False-accept count (bad called good): $falseAccepts ($faPct%)')
    ..writeln('')
    ..writeln('Confusion Matrix (rows=actual, cols=predicted):')
    ..writeln('actual \\ pred   | good | blurry | glare | label_missing');

  for (final actual in classes) {
    final row = matrix[actual]!;
    buf.writeln(
      '${actual.wire.padRight(15)} | '
      '${row[GateClass.good].toString().padLeft(4)} | '
      '${row[GateClass.blurry].toString().padLeft(6)} | '
      '${row[GateClass.glare].toString().padLeft(5)} | '
      '${row[GateClass.labelMissing].toString().padLeft(13)}',
    );
  }

  final reportFile = File('assets/gate-report.txt');
  await reportFile.writeAsString(buf.toString());
  stdout.write(buf.toString());
}
