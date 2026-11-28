import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:record/record.dart';

/// Captures 16kHz 16-bit mono PCM microphone audio for Gemini Live API.
class MicrophoneController {
  MicrophoneController({this._recorder});

  AudioRecorder? _recorder;
  StreamSubscription<Uint8List>? _micSubscription;
  bool _isRecording = false;
  bool _isMuted = false;

  bool get isRecording => _isRecording;
  bool get isMuted => _isMuted;

  /// Mutes or unmutes outgoing PCM chunks without tearing down the mic stream.
  void setMuted(bool muted) {
    _isMuted = muted;
  }

  /// Starts streaming 16kHz mono 16-bit PCM audio chunks to [onPcmChunk].
  Future<bool> start(void Function(Uint8List chunk) onPcmChunk) async {
    final recorder = _recorder ??= AudioRecorder();
    if (!await recorder.hasPermission()) return false;

    final stream = await recorder.startStream(
      const RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: 16000,
        numChannels: 1,
        echoCancel: true,
        noiseSuppress: true,
        autoGain: true,
      ),
    );

    _isRecording = true;
    _micSubscription = stream.listen((chunk) {
      if (!_isMuted) onPcmChunk(chunk);
    });
    return true;
  }

  Future<void> stop() async {
    if (!_isRecording) return;
    _isRecording = false;
    await _micSubscription?.cancel();
    _micSubscription = null;
    await _recorder?.stop();
  }

  Future<void> dispose() async {
    await stop();
    await _recorder?.dispose();
    _recorder = null;
  }
}
