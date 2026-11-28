# AGENTS.md — Chef Gemini Workshop Guide for AI Coding Agents

This file gives AI coding agents (GitHub Copilot, Antigravity, Cursor, Gemini CLI, etc.) the exact architecture, package versions, and invariants of **Chef Gemini** so generated code compiles cleanly and works on Flutter Web (Chrome) as well as mobile/desktop.

## Project Overview

**Chef Gemini** is a Flutter application demonstrating real-time multimodal AI with:
- **Firebase AI Logic** (`firebase_ai: ^5.2.0`) — Gemini Live API (`gemini-3.8-live`) for bidirectional voice + vision + tool calling + built-in `Tool.googleSearch()`, and `gemini-3.1-flash-lite-image` for AI culinary image generation (Step 5 Bonus).
- **Firebase App Check** (`firebase_app_check: ^0.5.2`) — protected with limited-use tokens (`useLimitedUseAppCheckTokens: true`) and a debug token loaded from a gitignored `workshop.env.json` via `--dart-define-from-file=workshop.env.json` (or `--dart-define=APP_CHECK_DEBUG_TOKEN=<token>`).
- **A2UI / GenUI** (`a2ui_core: ^0.7.0`, `a2ui_flutter: ^0.3.0`) — hybrid component catalog (`basicCatalog().derive(...)`) rendering dual surfaces (`main_recipe_surface` and stacked `spotlight_surface`) with bidirectional touch-to-voice sync.
- **Modular Audio & Vision** — `MicrophoneController` (`record`, 16kHz 16-bit mono PCM with instant mute), `SpeakerController` (`flutter_soloud`, 24kHz 16-bit mono PCM with instant barge-in `interrupt()`, initialized via `web/index.html` `init_soloud.js`), and `CameraController` (`camera`, periodic JPEG frames).
- **State Management** — Single `CookingSessionCubit` (`flutter_bloc`) + plain immutable Dart models (zero codegen, zero `l10n`).

## Architecture Map

```
lib/
├── main.dart                                # Firebase + App Check init, MultiRepositoryProvider, BlocProvider<CookingSessionCubit>
├── a2ui/
│   ├── chef_catalog.dart                    # buildChefCatalog(): basicCatalog().derive(...) + 5 culinary components
│   ├── chef_message_processor.dart          # MessageProcessor + dual surfaces (main_recipe_surface, spotlight_surface)
│   └── components/                          # 5 custom A2UI ComponentImplementation builders
├── features/
│   └── cooking_session/
│       ├── bloc/cooking_session_cubit.dart  # Single Cubit: LiveAiService events, tool calls, mic mute, A2UI touch sync
│       ├── view/chef_home_screen.dart       # Main shell switching IntroView <-> CookingSessionView
│       └── widgets/                         # Consolidated culinary cards, VoiceHud (mic mute + text fallback), IntroView, CookingSessionView
├── models/                                  # Plain immutable Dart models (cooking_state.dart barrel)
├── services/
│   ├── microphone_controller.dart           # 16kHz PCM mic capture & mute
│   ├── speaker_controller.dart              # 24kHz SoLoud PCM playback, interrupt(), ValueListenable<bool> isSpeaking
│   ├── camera_controller.dart               # Periodic JPEG frame capture for sendVideoRealtime
│   ├── live_ai_service.dart                 # Gemini Live API (gemini-3.8-live) + Tool.googleSearch() + hardware wiring
│   ├── chef_live_tools.dart                 # 6 FunctionDeclaration constants + kChefSystemPrompt
│   └── image_generation_service.dart        # Always-on gemini-3.1-flash-lite-image generator + cache (Step 5 Bonus)
└── widgets/common/
    └── chef_image.dart                      # Renders AI image bytes or culinary placeholder icon
```

## Critical API & Runtime Invariants

Follow these strictly — do NOT regress them:

1. **Use `package:firebase_ai/firebase_ai.dart` (`^5.2.0`) only.**
   - Do **not** import deprecated `google_generative_ai` or `firebase_vertexai`.
   - Always instantiate with `FirebaseAI.googleAI(useLimitedUseAppCheckTokens: true)`.
   - Live model: `.liveGenerativeModel(model: 'gemini-3.8-live', tools: [Tool.functionDeclarations(...), Tool.googleSearch()], ...)`.
   - Image model (Step 5 Bonus): `.generativeModel(model: 'gemini-3.1-flash-lite-image', generationConfig: GenerationConfig(responseModalities: [ResponseModalities.image, ResponseModalities.text]))`.
2. **Gemini Live Audio & Barge-In**:
   - `LiveGenerationConfig` uses `responseModalities: [ResponseModalities.audio]`, `speechConfig: SpeechConfig(voiceName: 'Aoede', languageCode: 'en-US')`, and `RealtimeInputConfig` with `activityHandling: ActivityHandling.interrupt`.
   - Mic chunks are sent with `session.sendAudioRealtime(InlineDataPart('audio/pcm', pcmBytes))` (suppressed when `microphone.isMuted` is `true`).
   - Video frames are sent with `session.sendVideoRealtime(InlineDataPart('image/jpeg', bytes))`.
   - Text prompts are sent with `session.sendTextRealtime(prompt)`.
   - On `LiveServerContent` with `message.interrupted == true`, immediately call `await speaker.interrupt()`.
3. **Never deadlock `stopSession()`**:
   - Start `receiveSub?.cancel()` synchronously, then `await session.close()` **before** awaiting the cancel future. Awaiting `receiveSub.cancel()` before `session.close()` deadlocks the `async*` generator in `LiveSession.receive()`.
4. **Simple Tool Response Contract**:
   - On `LiveServerToolCall`, execute each `FunctionCall` in `CookingSessionCubit._executeSingleTool()` and return a concise `FunctionResponse` map (e.g., `{'status': 'rendered', ...}`).
5. **A2UI v1.0 Dual Surfaces**:
   - `main_recipe_surface` holds the active recipe flow (`RecipeIdeaCarousel`, `IngredientsBoard`, `CookingStepCard`, `RecipeCompletionCard`).
   - `spotlight_surface` stacks on top for mid-recipe culinary questions (`TechniqueSpotlightCard`) without deleting `main_recipe_surface` or losing the active step.
   - Local UI actions (`toggle_ingredient`, `view_ingredients`, `reset_session`) update Cubit/A2UI data models directly; conversational actions (`select_recipe`, `start_step_by_step`, `next_step`, `previous_step`, `ask_technique`, `return_to_recipe`, `finish_recipe`) forward a prompt via `_liveAiService.sendTextPrompt(...)`.
6. **Dart SDK & Code Style**:
   - Project targets Dart `^3.12.0` using standard explicit Dart 3 syntax (do **not** use Dart 3.13-only dot-shorthands or primary constructors).
   - Never commit `workshop.env.json` or hardcode a real Firebase App Check debug token into `lib/main.dart` or `.vscode/launch.json`.

## Commands

```bash
# Run on Flutter Web (Chrome) using workshop.env.json on a fixed port so mic/camera permissions persist
flutter run -d chrome --web-port=8080 --dart-define-from-file=workshop.env.json

# Static analysis & unit/widget tests
flutter analyze && flutter test

# Web production build verification
flutter build web --no-pub
```
