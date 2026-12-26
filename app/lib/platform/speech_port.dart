import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_tts/flutter_tts.dart';

/// Text-to-speech port for English & Hindi field prompts and readback.
abstract class TtsPort {
  Future<void> speak(String text, {required bool hindi});
  Future<void> stop();
}

class FlutterTtsPort implements TtsPort {
  FlutterTtsPort({FlutterTts? tts}) : _tts = tts ?? FlutterTts();

  final FlutterTts _tts;

  @override
  Future<void> speak(String text, {required bool hindi}) async {
    if (kIsWeb) return;
    await _tts.setLanguage(hindi ? 'hi-IN' : 'en-IN');
    await _tts.setSpeechRate(0.48);
    await _tts.speak(text);
  }

  @override
  Future<void> stop() async {
    if (kIsWeb) return;
    await _tts.stop();
  }
}

/// Offline speech recognizer interface (Stage 11: Whisper/Vosk on Web,
/// sherpa-onnx ready on Android). Feeds the same field note & `parseSpeech()`.
abstract class SpeechRecognizerPort {
  bool get isAvailable;
  Future<String> recordAndTranscribe({required bool hindi, int seconds = 5});
  Future<String> transcribeDemoOrAudio({required bool hindi});
}

class OfflineSpeechPort implements SpeechRecognizerPort {
  @override
  bool get isAvailable => false;

  @override
  Future<String> recordAndTranscribe({
    required bool hindi,
    int seconds = 5,
  }) async {
    return transcribeDemoOrAudio(hindi: hindi);
  }

  @override
  Future<String> transcribeDemoOrAudio({required bool hindi}) async {
    return hindi
        ? 'स्कूल के नल से सैंपल लिया। बोतल नंबर सत्रह है।'
        : 'School tap, bottle 17';
  }
}
