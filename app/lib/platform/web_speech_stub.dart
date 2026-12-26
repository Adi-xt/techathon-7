import 'dart:io' show Platform;

import 'package:flutter/services.dart';

import 'speech_port.dart';

SpeechRecognizerPort createPlatformSpeechPort() =>
    Platform.isAndroid ? AndroidSpeechPort() : OfflineSpeechPort();

/// Launches the device's speech input activity for a single field note.
class AndroidSpeechPort extends OfflineSpeechPort {
  static const _channel = MethodChannel('jalsaakshi/speech');

  @override
  bool get isAvailable => true;

  @override
  Future<String> recordAndTranscribe({
    required bool hindi,
    int seconds = 5,
  }) async {
    try {
      return await _channel.invokeMethod<String>('recognize', {
            'language': hindi ? 'hi-IN' : 'en-IN',
          }) ??
          '';
    } on PlatformException catch (error) {
      throw StateError(
        error.message ?? 'Voice input failed. You can type the note.',
      );
    }
  }
}
