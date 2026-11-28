import 'dart:async';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart';

import 'camera_controller.dart';
import 'chef_live_tools.dart';
import 'microphone_controller.dart';
import 'speaker_controller.dart';

/// Orchestrates the bidirectional Gemini Live API session (`gemini-3.8-live`)
/// with [MicrophoneController], [SpeakerController], and [CameraController].
class LiveAiService {
  LiveAiService({
    MicrophoneController? microphone,
    SpeakerController? speaker,
    CameraController? camera,
  }) : microphone = microphone ?? MicrophoneController(),
       speaker = speaker ?? SpeakerController(),
       camera = camera ?? CameraController();

  final MicrophoneController microphone;
  final SpeakerController speaker;
  final CameraController camera;

  VoidCallback? onConnecting;
  VoidCallback? onConnected;
  Future<void> Function(List<FunctionCall> calls)? onToolCalls;
  void Function({required String message, required bool returnToIdle})? onError;
  void Function(String errorMessage)? onDisconnected;

  LiveSession? _session;
  StreamSubscription<LiveServerResponse>? _receiveSub;
  bool _isConnecting = false;

  ValueListenable<bool> get isModelSpeaking => speaker.isSpeaking;
  bool get isMicMuted => microphone.isMuted;

  void setMicMuted(bool muted) => microphone.setMuted(muted);

  /// Connects to the Gemini Live API, initializes audio hardware, and triggers
  /// the initial greeting prompt.
  Future<void> startSession() async {
    if (_session != null || _isConnecting) return;
    _isConnecting = true;
    onConnecting?.call();

    try {
      final model = FirebaseAI.googleAI(useLimitedUseAppCheckTokens: true).liveGenerativeModel(
        model: 'gemini-3.8-live',
        liveGenerationConfig: LiveGenerationConfig(
          responseModalities: [ResponseModalities.audio],
          speechConfig: SpeechConfig(voiceName: 'Aoede', languageCode: 'en-US'),
          realtimeInputConfig: RealtimeInputConfig(
            automaticActivityDetection: ActivityDetectionConfig(
              startSensitivity: Sensitivity.low,
              endSensitivity: Sensitivity.low,
              prefixPaddingMS: 300,
              silenceDurationMS: 2000,
            ),
            activityHandling: ActivityHandling.interrupt,
            turnCoverage: TurnCoverage.onlyActivity,
          ),
        ),
        tools: [
          Tool.functionDeclarations([
            showRecipeStep,
            // TODO(workshop-step-3): Register the remaining 5 tools (`showRecipeIdeas`,
            // `showIngredients`, `answerCulinaryQuestion`, `returnToRecipe`, `finishRecipe`).
          ]),
          // TODO(workshop-step-4): Attach `Tool.googleSearch()` for live web grounding.
        ],
        systemInstruction: Content.system(kChefSystemPrompt),
      );
      final session = await model.connect();
      _session = session;
      _receiveSub = session.receive().listen(
        _handleServerResponse,
        onError: (Object error, StackTrace _) {
          onError?.call(
            message: 'Could not start Chef Gemini live session: $error',
            returnToIdle: false,
          );
        },
        onDone: _handleServerClosed,
      );

      await speaker.init();
      await microphone.start((pcmBytes) {
        final activeSession = _session;
        if (activeSession == null) return;
        unawaited(activeSession.sendAudioRealtime(InlineDataPart('audio/pcm', pcmBytes)));
      });

      onConnected?.call();
      await session.sendTextRealtime(_initialGreetingPrompt);
    } catch (e) {
      await stopSession();
      onError?.call(message: 'Could not start Chef Gemini live session: $e', returnToIdle: true);
    } finally {
      _isConnecting = false;
    }
  }

  /// Closes the Live session and stops mic, speaker, and camera without
  /// deadlocking `LiveSession.receive()`.
  Future<void> stopSession() async {
    _isConnecting = false;

    final session = _session;
    _session = null;
    final receiveSub = _receiveSub;
    _receiveSub = null;

    // Start cancelling synchronously, then close the session BEFORE awaiting
    // cancelFuture so LiveSession.receive() cannot deadlock.
    final cancelFuture = receiveSub?.cancel();
    try {
      await session?.close();
      await cancelFuture?.timeout(const Duration(seconds: 1));
    } catch (_) {}

    await _stopHardware();
  }

  Future<void> sendToolResponses(List<FunctionResponse> responses) async {
    final session = _session;
    if (session == null || responses.isEmpty) return;
    await session.sendToolResponse(responses);
  }

  Future<void> sendTextPrompt(String prompt, {bool interruptPlayback = true}) async {
    final session = _session;
    if (session == null) return;
    if (interruptPlayback) {
      await speaker.interrupt();
    }
    await session.sendTextRealtime(prompt);
  }

  Future<String?> setCameraEnabled(bool enabled) async {
    if (!enabled) {
      await camera.stop();
      return null;
    }

    // TODO(workshop-step-4): Start `camera.start(onFrameCaptured: ...)` and stream
    // JPEG frames with `sendVideoRealtime(InlineDataPart('image/jpeg', bytes))`,
    // then send a text prompt telling Chef Gemini the camera is active.
    return 'Camera vision not wired yet (Step 4)';
  }

  Future<void> _handleServerResponse(LiveServerResponse response) async {
    final message = response.message;
    if (message is LiveServerContent) {
      if (message.interrupted == true) {
        await speaker.interrupt();
      }

      final parts = message.modelTurn?.parts ?? const <Part>[];
      for (final part in parts) {
        if (part is InlineDataPart && part.mimeType.startsWith('audio/')) {
          speaker.enqueue(part.bytes);
        }
      }
    } else if (message is LiveServerToolCall) {
      final calls = message.functionCalls ?? const <FunctionCall>[];
      if (calls.isEmpty) return;
      await onToolCalls?.call(calls);
    }
  }

  Future<void> _handleServerClosed() async {
    if (_session == null) return;
    _session = null;
    _receiveSub = null;
    await _stopHardware();
    onDisconnected?.call('The live session was closed by the server.');
  }

  Future<void> _stopHardware() async {
    await camera.stop();
    await microphone.stop();
    await speaker.stop();
  }

  Future<void> dispose() async {
    await stopSession();
    await microphone.dispose();
    await speaker.dispose();
  }
}

// TODO(workshop-step-3): Update `_initialGreetingPrompt` to silently call
// `show_recipe_ideas` on startup so the A2UI recipe carousel appears immediately.
const _initialGreetingPrompt =
    'The user just pressed the play button to start cooking! '
    'Greet the user warmly in English with a Portuguese accent ("Olá!"), '
    'ask what they want to cook today, and offer to guide them step by step '
    'using `show_recipe_step`.';
