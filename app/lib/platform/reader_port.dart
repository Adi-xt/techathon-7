import 'dart:convert';
import 'dart:typed_data';

import '../domain/intake.dart';

const bool _isWeb = bool.fromEnvironment('dart.library.js_interop');

class CodeReadResult {
  const CodeReadResult({
    this.bottleCode,
    this.labelCode,
    required this.confidence,
    required this.rawText,
    required this.durationMs,
    required this.engine,
    required this.engineVersion,
    this.error,
  });

  final String? bottleCode;
  final String? labelCode;
  final double confidence;
  final String rawText;
  final int durationMs;
  final String engine;
  final String engineVersion;
  final String? error;
}

/// Interface for reading the two printed codes (`B-...` and `S-...`) from a
/// gate-accepted photo (§7, §9).
abstract class CodeReaderPort {
  Future<CodeReadResult> readCodes(
    Uint8List photoBytes, {
    bool highResRetry = false,
  });
}

/// Parses two codes (`B-<digits>` and `S-<digits>`) from raw OCR text,
/// enforcing the single-bottle guard from `public/vision.js`.
({String? bottleCode, String? labelCode, String? error}) extractTwoCodes(
  String rawText,
) {
  final compact = rawText.replaceAll(RegExp(r'[ \t]'), '');
  final matches = RegExp(r'([BS])-?(\d{1,8})(?![-?\d])', caseSensitive: false)
      .allMatches(compact)
      .toList();

  final bottles = <String>{};
  final labels = <String>{};
  for (final m in matches) {
    final prefix = m.group(1)!.toUpperCase();
    final code = normCode('$prefix-${m.group(2)}');
    if (prefix == 'B') {
      bottles.add(code);
    } else {
      labels.add(code);
    }
  }

  if (bottles.length > 1 || labels.length > 1) {
    return (
      bottleCode: null,
      labelCode: null,
      error: 'Multiple IDs in view. Photograph just one bottle.',
    );
  }
  if (bottles.length == 1 && labels.length == 1) {
    return (
      bottleCode: bottles.first,
      labelCode: labels.first,
      error: null,
    );
  }
  return (
    bottleCode: bottles.firstOrNull,
    labelCode: labels.firstOrNull,
    error: 'Could not read both codes. Fill the frame with B- and S- labels.',
  );
}

/// Routes code reading across:
/// 1. [realPhotoReader] (ML Kit on Android/iOS)
/// 2. [trainedTagReader] (`TagCharMLP-v1` neural character recognizer)
/// 3. [webTesseractReader] (Tesseract.js WASM on Web for arbitrary photos)
/// 4. Synthetic demo tag fallback (for lightweight tests without model assets)
class CompositeCodeReader implements CodeReaderPort {
  CompositeCodeReader({
    CodeReaderPort? realPhotoReader,
    CodeReaderPort? trainedTagReader,
    CodeReaderPort? webTesseractReader,
  })  : _realPhotoReader = realPhotoReader,
        _trainedTagReader = trainedTagReader,
        _webTesseractReader = webTesseractReader;

  final CodeReaderPort? _realPhotoReader;
  final CodeReaderPort? _trainedTagReader;
  final CodeReaderPort? _webTesseractReader;

  static const String demoTagPrefix = 'JALSAAKSHI_DEMO:';

  @override
  Future<CodeReadResult> readCodes(
    Uint8List photoBytes, {
    bool highResRetry = false,
  }) async {
    final sw = Stopwatch()..start();

    // 1. On Android/iOS, prefer ML Kit on-device recognizer
    if (_realPhotoReader != null && !_isWeb) {
      final mlkitRes = await _realPhotoReader.readCodes(
        photoBytes,
        highResRetry: highResRetry,
      );
      if (mlkitRes.error == null) return mlkitRes;
    }

    // 2. Run our trained TagCharMLP-v1 neural recognizer directly on image pixels
    if (_trainedTagReader != null) {
      final tagRes = await _trainedTagReader.readCodes(
        photoBytes,
        highResRetry: highResRetry,
      );
      if (tagRes.error == null) return tagRes;
    }

    // 3. On Web, fall back to local Tesseract.js WASM for wild background photos
    if (_webTesseractReader != null && _isWeb) {
      final tessRes = await _webTesseractReader.readCodes(
        photoBytes,
        highResRetry: highResRetry,
      );
      if (tessRes.error == null ||
          tessRes.bottleCode != null ||
          tessRes.labelCode != null) {
        return tessRes;
      }
    }

    // 4. Fallback for demo images when model assets aren't loaded (e.g. unit tests)
    final demoText = _extractDemoTag(photoBytes);
    if (demoText != null) {
      sw.stop();
      final parsed = extractTwoCodes(demoText);
      return CodeReadResult(
        bottleCode: parsed.bottleCode,
        labelCode: parsed.labelCode,
        confidence: 0.96,
        rawText: demoText,
        durationMs: sw.elapsedMilliseconds,
        engine: 'demo_reader',
        engineVersion: '1.0',
        error: parsed.error,
      );
    }

    sw.stop();
    return CodeReadResult(
      confidence: 0.0,
      rawText: '',
      durationMs: sw.elapsedMilliseconds,
      engine: _isWeb ? 'web_reader' : 'unconfigured',
      engineVersion: '1.0',
      error: 'Could not read both codes. Fill the frame with B- and S- labels.',
    );
  }

  String? _extractDemoTag(Uint8List bytes) {
    final needle = utf8.encode(demoTagPrefix);
    if (bytes.length < needle.length) return null;
    for (var i = 0; i <= bytes.length - needle.length; i++) {
      var match = true;
      for (var j = 0; j < needle.length; j++) {
        if (bytes[i + j] != needle[j]) {
          match = false;
          break;
        }
      }
      if (match) {
        final start = i + needle.length;
        var end = start;
        while (end < bytes.length &&
            bytes[end] != 0 &&
            bytes[end] != 0xFF &&
            end - start < 64) {
          end++;
        }
        return utf8.decode(bytes.sublist(start, end), allowMalformed: true);
      }
    }
    return null;
  }
}
