import 'dart:io';
import 'dart:typed_data';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'reader_port.dart';

CodeReaderPort? createPlatformCodeReader() {
  if (Platform.isAndroid || Platform.isIOS) {
    return MlKitCodeReader();
  }
  return null;
}

/// On-device ML Kit text recognizer for Android/iOS (§9 Option A).
class MlKitCodeReader implements CodeReaderPort {
  MlKitCodeReader({TextRecognizer? recognizer})
      : _recognizer = recognizer ?? TextRecognizer(script: TextRecognitionScript.latin);

  final TextRecognizer _recognizer;

  @override
  Future<CodeReadResult> readCodes(
    Uint8List photoBytes, {
    bool highResRetry = false,
  }) async {
    final sw = Stopwatch()..start();
    final dir = await getTemporaryDirectory();
    final tempFile = File(p.join(
      dir.path,
      'scan_${DateTime.now().microsecondsSinceEpoch}.jpg',
    ));

    try {
      var bytesToWrite = photoBytes;
      if (highResRetry) {
        final decoded = img.decodeImage(photoBytes);
        if (decoded != null) {
          // Center crop around the bottle labels and upscale for higher-res retry
          final cx = (decoded.width * 0.1).round();
          final cy = (decoded.height * 0.15).round();
          final cw = (decoded.width * 0.8).round();
          final ch = (decoded.height * 0.7).round();
          final cropped = img.copyCrop(decoded, x: cx, y: cy, width: cw, height: ch);
          bytesToWrite = Uint8List.fromList(img.encodeJpg(cropped, quality: 95));
        }
      }

      await tempFile.writeAsBytes(bytesToWrite, flush: true);
      final inputImage = InputImage.fromFilePath(tempFile.path);
      final recognized = await _recognizer.processImage(inputImage);
      sw.stop();

      final raw = recognized.text;
      final parsed = extractTwoCodes(raw);
      final conf = recognized.blocks.isEmpty
          ? 0.0
          : (parsed.error == null ? 0.90 : 0.45);

      return CodeReadResult(
        bottleCode: parsed.bottleCode,
        labelCode: parsed.labelCode,
        confidence: conf,
        rawText: raw,
        durationMs: sw.elapsedMilliseconds,
        engine: 'mlkit_latin',
        engineVersion: '1.0',
        error: parsed.error,
      );
    } catch (e) {
      sw.stop();
      return CodeReadResult(
        confidence: 0.0,
        rawText: '',
        durationMs: sw.elapsedMilliseconds,
        engine: 'mlkit_latin',
        engineVersion: '1.0',
        error: 'Label reader failed: $e',
      );
    } finally {
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
    }
  }
}
