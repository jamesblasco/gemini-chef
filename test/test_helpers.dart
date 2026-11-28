import 'package:chef_gemini/a2ui/a2ui.dart';
import 'package:chef_gemini/features/cooking_session/bloc/bloc.dart';
import 'package:chef_gemini/models/cooking_state.dart';
import 'package:chef_gemini/services/services.dart';
import 'package:chef_gemini/theme/chef_theme.dart';
import 'package:firebase_ai/firebase_ai.dart' show FunctionCall, FunctionResponse;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Deterministic [ImageGenerationService] fake for offline tests.
class FakeImageGenerationService extends ImageGenerationService {
  FakeImageGenerationService({this.cannedBytes});

  final Uint8List? cannedBytes;
  final List<String> preloadedQueries = [];
  final Map<String, ValueNotifier<ResolvedImage>> _fakeNotifiers = {};

  @override
  ValueListenable<ResolvedImage> watchImage(String query, {String category = 'food'}) {
    final trimmed = query.trim();
    return _fakeNotifiers.putIfAbsent('$category::$trimmed', () {
      if (cannedBytes != null && cannedBytes!.isNotEmpty) {
        return ValueNotifier(
          ResolvedImage(
            query: trimmed,
            source: ResolvedImageSource.aiGenerated,
            bytes: cannedBytes,
          ),
        );
      }
      return ValueNotifier(ResolvedImage.unavailable(trimmed));
    });
  }

  @override
  void preloadImage(String query, {required String category}) {
    preloadedQueries.add('$category::$query');
  }

  @override
  void dispose() {
    for (final n in _fakeNotifiers.values) {
      n.dispose();
    }
    _fakeNotifiers.clear();
    super.dispose();
  }
}

/// Deterministic [LiveAiService] fake for cubit and widget tests.
class FakeLiveAiService implements LiveAiService {
  final ValueNotifier<bool> _speaking = ValueNotifier<bool>(false);

  @override
  VoidCallback? onConnecting;
  @override
  VoidCallback? onConnected;
  @override
  Future<void> Function(List<FunctionCall> calls)? onToolCalls;
  @override
  void Function({
    required String message,
    required bool returnToIdle,
  })?
  onError;
  @override
  void Function(String errorMessage)? onDisconnected;

  int startSessionCalls = 0;
  int stopSessionCalls = 0;
  final List<String> sentPrompts = [];
  final List<List<FunctionResponse>> sentToolResponses = [];
  bool _isMicMuted = false;
  bool lastCameraEnabled = false;
  String? cameraEnableError;

  @override
  ValueListenable<bool> get isModelSpeaking => _speaking;

  @override
  bool get isMicMuted => _isMicMuted;

  @override
  void setMicMuted(bool muted) => _isMicMuted = muted;

  @override
  MicrophoneController get microphone => throw UnimplementedError();

  @override
  SpeakerController get speaker => throw UnimplementedError();

  @override
  CameraController get camera => throw UnimplementedError();

  void emitSpeaking(bool speaking) => _speaking.value = speaking;

  Future<void> emitToolCalls(List<FunctionCall> calls) async {
    await onToolCalls?.call(calls);
  }

  @override
  Future<void> startSession() async {
    startSessionCalls++;
    onConnecting?.call();
    onConnected?.call();
  }

  @override
  Future<void> stopSession() async {
    stopSessionCalls++;
  }

  @override
  Future<void> sendToolResponses(List<FunctionResponse> responses) async {
    sentToolResponses.add(responses);
  }

  @override
  Future<void> sendTextPrompt(String prompt, {bool interruptPlayback = true}) async {
    sentPrompts.add(prompt);
  }

  @override
  Future<String?> setCameraEnabled(bool enabled) async {
    if (enabled && cameraEnableError != null) return cameraEnableError;
    lastCameraEnabled = enabled;
    return null;
  }

  @override
  Future<void> dispose() async {
    _speaking.dispose();
  }
}

/// Complete test harness wiring [FakeLiveAiService], [FakeImageGenerationService],
/// [ChefMessageProcessor], and [CookingSessionCubit].
class ChefTestHarness {
  ChefTestHarness({
    FakeLiveAiService? liveAiService,
    FakeImageGenerationService? imageService,
    ChefMessageProcessor? messageProcessor,
  }) : liveAiService = liveAiService ?? FakeLiveAiService(),
       imageService = imageService ?? FakeImageGenerationService(),
       messageProcessor = messageProcessor ?? ChefMessageProcessor() {
    cubit = CookingSessionCubit(
      liveAiService: this.liveAiService,
      imageService: this.imageService,
      messageProcessor: this.messageProcessor,
    );
  }

  final FakeLiveAiService liveAiService;
  final FakeImageGenerationService imageService;
  final ChefMessageProcessor messageProcessor;
  late final CookingSessionCubit cubit;

  Widget wrapApp(Widget home) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ImageGenerationService>.value(value: imageService),
        RepositoryProvider<LiveAiService>.value(value: liveAiService),
        RepositoryProvider<ChefMessageProcessor>.value(value: messageProcessor),
      ],
      child: BlocProvider<CookingSessionCubit>.value(
        value: cubit,
        child: MaterialApp(theme: ChefTheme.dark(), home: home),
      ),
    );
  }

  Future<void> dispose() async {
    await cubit.close();
    messageProcessor.dispose();
    imageService.dispose();
    await liveAiService.dispose();
  }
}
