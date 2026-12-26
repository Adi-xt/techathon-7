import 'dart:convert';
import 'dart:js_interop';

import 'speech_port.dart';

@JS('jalsaakshiRecordAndTranscribe')
external JSPromise<JSString> _recordAndTranscribeJs(
  JSBoolean isHindi,
  JSNumber seconds,
);

SpeechRecognizerPort createPlatformSpeechPort() => WebSpeechPort();

/// Web Speech ASR using local Whisper (English) and Vosk (Hindi) in `web/speech/`.
class WebSpeechPort implements SpeechRecognizerPort {
  @override
  bool get isAvailable => true;

  @override
  Future<String> recordAndTranscribe({
    required bool hindi,
    int seconds = 5,
  }) async {
    final jsRes = await _recordAndTranscribeJs(hindi.toJS, seconds.toJS).toDart;
    final map = jsonDecode(jsRes.toDart) as Map<String, dynamic>;
    final err = map['error'] as String?;
    if (err != null && err.isNotEmpty) {
      throw StateError(err);
    }
    return map['text'] as String? ?? '';
  }

  @override
  Future<String> transcribeDemoOrAudio({required bool hindi}) async {
    return hindi
        ? 'स्कूल के नल से सैंपल लिया। बोतल नंबर सत्रह है।'
        : 'School tap, bottle 17';
  }
}
