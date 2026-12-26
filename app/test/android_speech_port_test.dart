import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jalsaakshi/platform/web_speech_stub.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('jalsaakshi/speech');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final speech = AndroidSpeechPort();

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test(
    'requests Indian language codes and returns the device transcript',
    () async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'recognize');
        return switch (call.arguments['language']) {
          'hi-IN' => 'बोतल नंबर तेईस',
          'en-IN' => 'Bottle number forty two',
          _ => throw StateError('Unexpected language'),
        };
      });
      expect(await speech.recordAndTranscribe(hindi: true), 'बोतल नंबर तेईस');
      expect(
        await speech.recordAndTranscribe(hindi: false),
        'Bottle number forty two',
      );
    },
  );

  test('cancelling returns no transcript', () async {
    messenger.setMockMethodCallHandler(channel, (_) async => null);
    expect(await speech.recordAndTranscribe(hindi: false), isEmpty);
  });

  test(
    'recognition failures surface a message without substituting demo text',
    () async {
      messenger.setMockMethodCallHandler(channel, (_) async {
        throw PlatformException(
          code: 'unavailable',
          message: 'Type the note instead.',
        );
      });
      await expectLater(
        speech.recordAndTranscribe(hindi: true),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            'Type the note instead.',
          ),
        ),
      );
    },
  );
}
