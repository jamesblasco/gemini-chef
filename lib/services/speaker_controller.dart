import 'package:flutter/foundation.dart';
import 'package:flutter_soloud/flutter_soloud.dart';

/// Plays 24kHz 16-bit mono PCM audio streamed from Gemini Live API via
/// `flutter_soloud`, supporting instant barge-in interruption.
class SpeakerController {
  final ValueNotifier<bool> _isSpeaking = ValueNotifier<bool>(false);

  AudioSource? _outputStream;
  SoundHandle? _outputHandle;

  ValueListenable<bool> get isSpeaking => _isSpeaking;

  /// Initializes the low-latency SoLoud playback engine.
  Future<void> init() async {
    if (!SoLoud.instance.isInitialized) {
      await SoLoud.instance.init(sampleRate: 24000, channels: Channels.mono, bufferSize: 1024);
    }

    if (_outputStream != null) return;
    _outputStream = SoLoud.instance.setBufferStream(
      maxBufferSizeBytes: 1024 * 1024 * 32,
      bufferingType: BufferingType.released,
      bufferingTimeNeeds: 0.12,
      sampleRate: 24000,
      channels: Channels.mono,
      format: BufferType.s16le,
      onBuffering: (isBuffering, _, _) {
        _isSpeaking.value = !isBuffering;
      },
    );
    _outputHandle = SoLoud.instance.play(_outputStream!);
  }

  /// Appends a 24kHz 16-bit mono PCM audio chunk to the playback buffer.
  void enqueue(Uint8List pcmBytes) {
    if (pcmBytes.isEmpty) return;
    _isSpeaking.value = true;

    final stream = _outputStream;
    if (SoLoud.instance.isInitialized && stream != null) {
      SoLoud.instance.addAudioDataStream(stream, pcmBytes);
    }
  }

  /// Clears buffered playback immediately on user barge-in.
  Future<void> interrupt() async {
    _isSpeaking.value = false;

    final stream = _outputStream;
    if (SoLoud.instance.isInitialized && stream != null) {
      SoLoud.instance.resetBufferStream(stream);
    }
  }

  Future<void> stop() async {
    _isSpeaking.value = false;

    if (!SoLoud.instance.isInitialized) return;

    final handle = _outputHandle;
    final stream = _outputStream;
    _outputHandle = null;
    _outputStream = null;

    if (handle != null && SoLoud.instance.getIsValidVoiceHandle(handle)) {
      await SoLoud.instance.stop(handle);
    }
    if (stream != null) {
      await SoLoud.instance.disposeSource(stream);
    }
  }

  Future<void> dispose() async {
    await stop();
    _isSpeaking.dispose();
  }
}
