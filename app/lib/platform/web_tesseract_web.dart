import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'reader_port.dart';

@JS('jalsaakshiRunTesseract')
external JSPromise<JSString> _runTesseractJs(JSString base64Jpeg);

CodeReaderPort? createWebTesseractReader() => WebTesseractReader();

/// Web-only Tesseract.js reader using the local `web/ocr/` WASM bundle (§9 Option A).
class WebTesseractReader implements CodeReaderPort {
  @override
  Future<CodeReadResult> readCodes(
    Uint8List photoBytes, {
    bool highResRetry = false,
  }) async {
    final sw = Stopwatch()..start();
    try {
      final b64 = base64Encode(photoBytes);
      final jsRes = await _runTesseractJs(b64.toJS).toDart;
      sw.stop();

      final decoded = jsonDecode(jsRes.toDart) as Map<String, dynamic>;
      final err = decoded['error'] as String?;
      if (err != null && err.isNotEmpty) {
        return CodeReadResult(
          confidence: 0.0,
          rawText: '',
          durationMs: sw.elapsedMilliseconds,
          engine: 'tesseract_js',
          engineVersion: '5.x',
          error: err,
        );
      }

      final raw = decoded['text'] as String? ?? '';
      final conf = (decoded['confidence'] as num?)?.toDouble() ?? 0.0;
      final parsed = extractTwoCodes(raw);
      return CodeReadResult(
        bottleCode: parsed.bottleCode,
        labelCode: parsed.labelCode,
        confidence: conf,
        rawText: raw,
        durationMs: sw.elapsedMilliseconds,
        engine: 'tesseract_js',
        engineVersion: '5.x',
        error: parsed.error,
      );
    } catch (e) {
      sw.stop();
      return CodeReadResult(
        confidence: 0.0,
        rawText: '',
        durationMs: sw.elapsedMilliseconds,
        engine: 'tesseract_js',
        engineVersion: '5.x',
        error: 'Web Tesseract unavailable: $e',
      );
    }
  }
}
