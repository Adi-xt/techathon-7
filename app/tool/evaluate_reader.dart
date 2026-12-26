import 'dart:io';

import 'package:jalsaakshi/platform/trained_tag_reader.dart';

/// Evaluates [TrainedTagReader] (`TagCharMLP-v1`) on raw held-out `good`
/// JPEG photos in `tool/ml/heldout_gate/good/` (bottles B-50..B-69, 3 lightings,
/// NO metadata tags) and writes `assets/reader-report.txt`.
Future<void> main() async {
  final modelJson = await File('assets/models/tag_ocr_model.json').readAsString();
  final reader = TrainedTagReader()..loadFromJsonString(modelJson);

  final dir = Directory('tool/ml/heldout_gate/good');
  if (!await dir.exists()) {
    stderr.writeln('Missing tool/ml/heldout_gate/good. Run train_gate.py first.');
    exit(1);
  }

  final files = dir
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.jpg'))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));

  var total = 0;
  var exactBoth = 0;
  var inventedCode = 0;
  var unreadable = 0;
  var totalMs = 0;

  for (final file in files) {
    final name = file.uri.pathSegments.last;
    final parts = name.split('_');
    final expectedB = parts[0];
    final expectedS = parts[1];

    final bytes = await file.readAsBytes();
    final res = await reader.readCodes(bytes);
    total++;
    totalMs += res.durationMs;

    if (res.error != null || res.bottleCode == null || res.labelCode == null) {
      unreadable++;
    } else if (res.bottleCode == expectedB && res.labelCode == expectedS) {
      exactBoth++;
    } else {
      inventedCode++;
    }
  }

  final exactPct = total == 0 ? '0.0' : (exactBoth / total * 100).toStringAsFixed(1);
  final invPct = total == 0 ? '0.0' : (inventedCode / total * 100).toStringAsFixed(1);
  final avgMs = total == 0 ? 0 : (totalMs / total).round();

  final buf = StringBuffer()
    ..writeln('JalSaakshi Code Reader Evaluation Report')
    ..writeln('Model: ${reader.modelName} (128x64 ReLU MLP + valley splitter, 13 classes: 0-9, B, S, -)')
    ..writeln('Held-out fixtures: 25 Wikimedia bottle photos with composited labels. OCR reads image pixels.')
    ..writeln('Total good photos: $total')
    ..writeln('Exact-read rate (both B & S exact): $exactBoth/$total ($exactPct%)')
    ..writeln('Unreadable / incomplete: $unreadable/$total')
    ..writeln('Wrong / invented code rate: $inventedCode/$total ($invPct%)')
    ..writeln('Mean inference latency: $avgMs ms/photo');

  final reportFile = File('assets/reader-report.txt');
  await reportFile.writeAsString(buf.toString());
  stdout.write(buf.toString());
}
