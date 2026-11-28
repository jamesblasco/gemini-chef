import 'dart:typed_data';

import 'package:chef_gemini/services/microphone_controller.dart';
import 'package:chef_gemini/services/speaker_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MicrophoneController', () {
    test('starts not recording and disposes cleanly', () async {
      final mic = MicrophoneController();
      expect(mic.isRecording, isFalse);

      await mic.dispose();
    });
  });

  group('SpeakerController', () {
    test('enqueue tracks speaking state and interrupt resets immediately', () async {
      final speaker = SpeakerController();
      expect(speaker.isSpeaking.value, isFalse);

      // 48,000 bytes = 1 second of 24kHz 16-bit mono PCM.
      speaker.enqueue(Uint8List(48000));
      expect(speaker.isSpeaking.value, isTrue);

      await speaker.interrupt();
      expect(speaker.isSpeaking.value, isFalse);

      await speaker.dispose();
    });
  });
}
