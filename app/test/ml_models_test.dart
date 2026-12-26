import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jalsaakshi/domain/models.dart';
import 'package:jalsaakshi/platform/trained_gate.dart';
import 'package:jalsaakshi/platform/trained_tag_reader.dart';

void main() {
  group('Stage 8 & 9 Trained Real-World ML Models', () {
    late TrainedPhotoGate gate;
    late TrainedTagReader reader;

    setUpAll(() async {
      final gateJson =
          await File('assets/models/photo_gate_model.json').readAsString();
      gate = TrainedPhotoGate()..loadFromJsonString(gateJson);

      final ocrJson =
          await File('assets/models/tag_ocr_model.json').readAsString();
      reader = TrainedTagReader()..loadFromJsonString(ocrJson);
    });

    test('PhotoGateMLP-v3-Real classifies unseen real-world held-out photos with 0 false accepts', () async {
      expect(gate.isLoaded, isTrue);
      var goodCorrect = 0;
      var goodTotal = 0;
      for (final cls in GateClass.values) {
        final dir = Directory('tool/ml/heldout_gate/${cls.wire}');
        final files = dir
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.jpg'))
            .toList();
        expect(files, isNotEmpty);
        for (final f in files) {
          final res = await gate.evaluate(await f.readAsBytes());
          if (cls != GateClass.good) {
            expect(
              res.gateClass,
              isNot(GateClass.good),
              reason: 'False accept on ${f.path}',
            );
          } else {
            goodTotal++;
            if (res.gateClass == GateClass.good) goodCorrect++;
          }
        }
      }
      expect(goodTotal, 25);
      expect(goodCorrect, greaterThanOrEqualTo(23));
    });

    test('TagCharMLP-v2-Real reads untagged unseen real bottle photos with 0 invented codes', () async {
      expect(reader.isLoaded, isTrue);
      final dir = Directory('tool/ml/heldout_gate/good');
      final files = dir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.jpg'))
          .toList();
      expect(files, isNotEmpty);

      var exactCount = 0;
      for (final f in files) {
        final parts = f.uri.pathSegments.last.split('_');
        final expectedB = parts[0];
        final expectedS = parts[1];
        final res = await reader.readCodes(await f.readAsBytes());
        if (res.error == null) {
          expect(res.bottleCode, expectedB, reason: 'Invented bottle on ${f.path}');
          expect(res.labelCode, expectedS, reason: 'Invented label on ${f.path}');
          exactCount++;
        }
      }
      expect(exactCount, greaterThanOrEqualTo(20));
    });
  });
}
