author: Jaime Blasco
summary: Build Chef Gemini, a real-time multimodal Flutter Web cooking assistant with Firebase AI Logic (Gemini Live API), Function Calling, A2UI dynamic surfaces, Live Vision, Google Search Grounding, and AI Image Generation.
id: chef-gemini-workshop
categories: flutter,firebase,ai,gemini
tags: web,live-api,a2ui,workshop
environments: Web
status: Published
analytics account:

# Build Chef Gemini: Real-Time Multimodal AI in Flutter Web

## Overview
Duration: 03:00

![Chef Gemini — 90-Minute Hands-On Workshop](assets/chef-gemini-hero.svg)

In this 90-minute live hands-on workshop, you will build **Chef Gemini** — an interactive, voice-first Flutter Web cooking assistant powered by **Firebase AI Logic (Gemini Live API)**, **Function Calling**, **A2UI v1.0 dynamic surfaces**, **Live Vision**, **Google Search Grounding**, and **AI Image Generation**.

You will start from a clean starter checkpoint (`step-0-starter`) where all audio, camera, and UI plumbing is already wired, and build the AI capabilities across **4 core steps + 1 optional bonus step**. Every step gives you two ways to build:
- **Option A — Short Manual Edit**: copy/write a focused block of Dart at the `TODO(workshop-step-N)` markers.
- **Option B — AI Coding Agent Prompt**: hand a precision prompt to your favorite AI coding agent (Antigravity, GitHub Copilot, Cursor, Gemini CLI) backed by [`AGENTS.md`](https://github.com/jamesblasco/gemini-chef/blob/main/AGENTS.md).

### Architecture Overview

![Chef Gemini Multimodal Architecture](assets/architecture-flow.svg)

### What you'll build

| Step | Time | What you'll wire | Checkpoint Branch |
|---|---|---|---|
| **Step 0** | 12 min | Clone starter, save one-time App Check debug token, verify Chrome audio/mic | `step-0-starter` |
| **Step 1** | 15 min | **1-on-1 Live Voice & Barge-In** (`gemini-3.8-live`, 16 kHz mic, 24 kHz SoLoud, VAD) | `step-1-live-voice` |
| **Step 2** | 15 min | **First Tool Call** (`show_recipe_step` → `CookingStepCard` directly on screen) | `step-2-first-tool` |
| **Step 3** | 20 min | **A2UI v1.0 & Full Catalog** (derive catalog, dual surfaces, in-place updates, all 6 tools) | `step-3-a2ui` |
| **Step 4** | 13 min | **Live Vision & Search Grounding** (webcam JPEG frames + `Tool.googleSearch()`) | `step-4-vision-grounding` |
| **Step 5** | Bonus | **AI Image Generation** (`gemini-3.1-flash-lite-image` food photography + cache) | `step-5-complete` (`main`) |
| **Wrap-Up** | 12 min | Step 5 live demo, production App Check hardening, anti-double-speak, and Q&A | `main` |

### Prerequisites

- **Flutter & Dart SDK**: Dart `^3.12.0` (standard explicit Dart 3 syntax; check with `flutter --version`).
- **Google Chrome** (targeting Flutter Web avoids Xcode, Android Studio, and CocoaPods setup).
- **VS Code** with the **Flutter** and **Dart** extensions installed.
- **Optional AI coding agent** (Antigravity, GitHub Copilot, Cursor, Gemini CLI, etc.).
- **Headphones + microphone** (recommended; `VoiceHud` includes a **Mute** toggle and **text/quick-prompt bar** for noisy rooms).
- **Workshop App Check Debug Token** shared by the facilitator at the start of the session.

<aside class="positive">
<strong>Falling behind?</strong> Every step has a clean, tested Git checkpoint branch (<code>step-0-starter</code> through <code>step-5-complete</code>). Run <code>git stash && git checkout step-N-...</code> at any time to catch up with the room.
</aside>

## Step 0: Environment Setup & Starter Tour
Duration: 12:00

**Checkpoint branch:** `step-0-starter`

### Goal
Verify your Flutter Web (Chrome) environment, save the facilitator's temporary App Check debug token **once** in a gitignored config file, and tour the starter architecture so you know where every piece lives.

### 1. Clone and check out the starter branch

```bash
git clone https://github.com/jamesblasco/gemini-chef.git
cd gemini-chef
git checkout step-0-starter
flutter pub get
```

Verify your Flutter/Dart SDK satisfies `^3.12.0`:

```bash
flutter --version
```

### 2. Save the Workshop App Check Debug Token (Once!)

The workshop uses a shared Firebase project (`chef-gemini-ai-2026`) protected by **Firebase App Check**. Copy the template file and paste the UUID shared by your facilitator into `workshop.env.json` (which is gitignored so you will never accidentally commit it):

```bash
cp workshop.env.example.json workshop.env.json
```

Open `workshop.env.json` and replace the placeholder:

```json
{
  "APP_CHECK_DEBUG_TOKEN": "<PASTE_FACILITATOR_UUID_HERE>"
}
```

### 3. Launch Chef Gemini in Chrome

**Option A — VS Code (Recommended)**
1. Open **Run and Debug** (`Cmd/Ctrl + Shift + D`).
2. Select **Chef Gemini (Chrome - Workshop)** (automatically loads `workshop.env.json` and pins port `8080`).
3. Press **F5**.

**Option B — Terminal**

```bash
flutter run -d chrome --web-port=8080 --dart-define-from-file=workshop.env.json
```

<aside class="positive">
<strong>Why <code>--web-port=8080</code>?</strong> Pinning the port keeps the browser origin (<code>http://localhost:8080</code>) constant across restarts so Chrome remembers your microphone and camera permissions instead of prompting every time you relaunch.
</aside>

### 4. Starter Architecture Tour

All hardware plumbing and visual widgets are already built in `step-0-starter` so we can spend 100% of our time on multimodal AI:

| Path | Responsibility |
|---|---|
| `lib/main.dart` | Initializes Firebase + `FirebaseAppCheck` (`WebDebugProvider`) from `APP_CHECK_DEBUG_TOKEN` and wires `MultiRepositoryProvider` + `CookingSessionCubit`. |
| `lib/services/microphone_controller.dart` | 16 kHz 16-bit mono PCM mic capture (`record`) with instant mute. |
| `lib/services/speaker_controller.dart` | 24 kHz 16-bit mono PCM playback (`flutter_soloud` via `web/index.html` `init_soloud.js`), instant barge-in `interrupt()`, and `ValueListenable<bool> isSpeaking`. |
| `lib/services/camera_controller.dart` | Periodic webcam JPEG frame capture (`camera`). |
| `lib/services/live_ai_service.dart` | Gemini Live API session orchestrator — **you will wire this across Steps 1–4**. |
| `lib/features/cooking_session/bloc/cooking_session_cubit.dart` | Single Cubit owning session state, tool execution, mic mute, and A2UI touch sync. |
| `lib/models/` | Plain immutable Dart models (zero codegen, zero `l10n`). |
| `lib/features/cooking_session/widgets/` | `IntroView`, `CookingSessionView`, noisy-room-friendly `VoiceHud`, and all 5 culinary cards. |

### 5. Verify Checklist

- App opens in Chrome at `http://localhost:8080` showing the **Chef Gemini** idle Play screen.
- **No** missing-token warning banner appears at the top.
- *(Optional)* Your AI coding agent can read `AGENTS.md`.

<aside class="negative">
<strong>Troubleshooting Step 0:</strong> If you see a missing-token banner or a <code>403 / App Check</code> error later, verify <code>workshop.env.json</code> exists in the project root, has valid JSON with no trailing spaces in the UUID, and that you launched with <code>--dart-define-from-file=workshop.env.json</code> (or VS Code's <code>Chef Gemini (Chrome - Workshop)</code> profile).
</aside>

## Step 1: 1-on-1 Live Voice & Barge-In
Duration: 15:00

**Target checkpoint branch:** `step-1-live-voice` • **Primary file:** `lib/services/live_ai_service.dart`

### Goal
Connect Chef Gemini to the **Gemini Live API** (`gemini-3.8-live`) over a single bidirectional WebSocket — streaming 16 kHz PCM microphone audio up, playing 24 kHz PCM voice audio down via SoLoud, and handling natural **barge-in** when you interrupt mid-sentence. **No tools yet!**

### Why This Matters
Traditional voice assistants chain Speech-to-Text → LLM → Text-to-Speech, adding seconds of latency and making interruptions awkward. The Gemini Live API processes raw audio natively over a persistent WebSocket:
1. **Limited-Use App Check Tokens** (`useLimitedUseAppCheckTokens: true`) mint single-use attestation tokens for high-value AI endpoints.
2. **Tuned Voice Activity Detection (VAD)** (`Sensitivity.low`, `silenceDurationMS: 2000`) prevents background workshop chatter from falsely triggering turns, while `ActivityHandling.interrupt` lets you cut in naturally.
3. **Instant Local Interruption**: when `LiveServerContent` arrives with `message.interrupted == true`, calling `await speaker.interrupt()` immediately flushes SoLoud's audio buffer so Chef Gemini stops talking in milliseconds.
4. **Deadlock-Free Shutdown (Already Pre-Wired!)**: `LiveSession.receive()` is an `async*` generator. Take a look at `stopSession()` in `live_ai_service.dart`: it starts `receiveSub?.cancel()` synchronously and awaits `session?.close()` **before** awaiting the cancel future so the stream never deadlocks.

### Option A — Short Manual Edit (~45 lines)

Open `lib/services/live_ai_service.dart` and complete the two `TODO(workshop-step-1)` markers:

#### 1. Connect the Live model and start audio streaming in `startSession()`

```dart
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
```

#### 2. Handle barge-in and 24 kHz PCM playback in `_handleServerResponse()`

```dart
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
}
```

### Option B — AI Agent Prompt

Copy and paste this prompt into your AI coding agent:

```text
Read AGENTS.md and lib/services/live_ai_service.dart.
Implement Step 1 (1-on-1 Gemini Live voice + barge-in, NO tools yet) wherever there is a TODO(workshop-step-1) marker in lib/services/live_ai_service.dart:
1. In startSession(), create a liveGenerativeModel via FirebaseAI.googleAI(useLimitedUseAppCheckTokens: true) using 'gemini-3.8-live', ResponseModalities.audio, SpeechConfig(voiceName: 'Aoede', languageCode: 'en-US'), ActivityDetectionConfig(startSensitivity: Sensitivity.low, endSensitivity: Sensitivity.low, prefixPaddingMS: 300, silenceDurationMS: 2000), ActivityHandling.interrupt, TurnCoverage.onlyActivity, and systemInstruction: Content.system(kChefSystemPrompt).
2. Connect the session, listen to session.receive(), initialize speaker.init(), stream 16kHz mic PCM chunks via session.sendAudioRealtime(InlineDataPart('audio/pcm', pcmBytes)), call onConnected?.call(), and send _initialGreetingPrompt via session.sendTextRealtime(...).
3. In _handleServerResponse(), handle LiveServerContent: call await speaker.interrupt() on message.interrupted == true, and pass audio/* InlineDataPart bytes to speaker.enqueue(part.bytes).
Run flutter analyze when done.
```

### Verify Checklist

- Tap **Play** in Chrome — the live stage appears and Chef Gemini greets you aloud (*"Olá!"*).
- **Voice & barge-in test**: Ask *"What Portuguese dishes do you recommend?"* and interrupt mid-sentence — Chef Gemini stops speaking immediately and responds to your interruption.
- **Noisy-room test**: Tap **Mute** in `VoiceHud` and type a message in the text bar — Chef Gemini responds seamlessly.
- Tap **Stop**, then **Play** again — the session closes and reconnects cleanly without hanging.

<aside class="negative">
<strong>No sound in Chrome?</strong> Browsers block WebAudio/SoLoud until a user gesture occurs, so always start via the <strong>Play</strong> button. If audio still doesn't play, hard-refresh (<code>Cmd/Ctrl + Shift + R</code>) and check Chrome DevTools Console to confirm <code>init_soloud.js</code> loaded cleanly.
</aside>

<aside class="positive">
<strong>Catch up anytime:</strong> <code>git stash && git checkout step-1-live-voice</code>
</aside>

## Step 2: First Tool Call — Render a Cooking Step
Duration: 15:00

**Target checkpoint branch:** `step-2-first-tool`
**Primary files:** `lib/services/chef_live_tools.dart`, `lib/services/live_ai_service.dart`, `lib/features/cooking_session/bloc/cooking_session_cubit.dart`

### Goal
Give Chef Gemini its **first structured tool** (`show_recipe_step`), wire the `LiveServerToolCall` → `FunctionResponse` round-trip, and see `CookingStepCard` render **directly on screen** inside `CookingSessionView` the moment Gemini calls it.

### How the Silent-Tool-First Round-Trip Works

![Step 2 Tool Calling Sequence](assets/tool-call-sequence.svg)

1. **One Tool, Immediate Visual Payoff**: `CookingSessionView` already renders `CookingStepCard` directly whenever `state.currentStep != null` (before A2UI is wired in Step 3).
2. **Clean Tool Response Contract**: Returning a concise map like `{'status': 'rendered', 'stepNumber': step.stepNumber, 'totalSteps': step.totalSteps}` tells Gemini the card is visible on screen so it can narrate the step aloud **once** without repeating itself.

### Option A — Short Manual Edit

#### 1. Verify `showRecipeStep` in `lib/services/chef_live_tools.dart` (`TODO(workshop-step-2)`)

Ensure `showRecipeStep` is declared with the structured fields `CookingStepCard` expects:

```dart
final showRecipeStep = FunctionDeclaration(
  'show_recipe_step',
  'Displays the current step-by-step instruction card and chef tip in English.',
  parameters: {
    'recipeTitle': Schema.string(),
    'stepNumber': Schema.integer(),
    'totalSteps': Schema.integer(),
    'title': Schema.string(),
    'instruction': Schema.string(),
    'chefTip': Schema.string(),
    'imageQuery': Schema.string(
      description: 'English visual description of this in-progress step.',
    ),
    'featuredTechnique': Schema.string(),
  },
  optionalParameters: ['chefTip', 'featuredTechnique'],
);
```

#### 2. Register the tool and handle `LiveServerToolCall` in `lib/services/live_ai_service.dart`

Pass `tools:` to `liveGenerativeModel(...)`:

```dart
tools: [
  Tool.functionDeclarations([showRecipeStep]),
],
```

Add the `LiveServerToolCall` branch inside `_handleServerResponse()`:

```dart
} else if (message is LiveServerToolCall) {
  final calls = message.functionCalls ?? const <FunctionCall>[];
  if (calls.isEmpty) return;
  await onToolCalls?.call(calls);
}
```

Implement `sendToolResponses()`:

```dart
Future<void> sendToolResponses(List<FunctionResponse> responses) async {
  final session = _session;
  if (session == null || responses.isEmpty) return;
  await session.sendToolResponse(responses);
}
```

#### 3. Execute the tool call in `lib/features/cooking_session/bloc/cooking_session_cubit.dart`

In `_executeToolCalls()` and `_executeSingleTool()`, parse `RecipeStepData`, emit state, and return the `FunctionResponse` map:

```dart
Future<void> _executeToolCalls(List<FunctionCall> calls) async {
  if (isClosed) return;
  final responses = [
    for (final call in calls)
      FunctionResponse(
        call.name,
        _executeSingleTool(call.name, call.args),
        id: call.id,
      ),
  ];
  await _liveAiService.sendToolResponses(responses);
}
```

And inside `_showCookingStep(Map<String, Object?> args)` (dispatched from `'show_recipe_step'`):

```dart
final step = RecipeStepData.fromJson(Map<String, dynamic>.from(args));
final rawTitle = args['recipeTitle'] as String?;
final title = (rawTitle != null && rawTitle.trim().isNotEmpty)
    ? rawTitle.trim()
    : (state.activeRecipeTitle.isNotEmpty ? state.activeRecipeTitle : 'Chef Gemini Recipe');

emit(
  state.copyWith(
    phase: CookingPhase.cookingStep,
    activeRecipeTitle: title,
    currentStep: step,
    errorMessage: null,
  ),
);

return {'status': 'rendered', 'stepNumber': step.stepNumber, 'totalSteps': step.totalSteps};
```

### Option B — AI Agent Prompt

```text
Read AGENTS.md, lib/services/chef_live_tools.dart, lib/services/live_ai_service.dart, and lib/features/cooking_session/bloc/cooking_session_cubit.dart.
Implement Step 2 (First Tool Call: show_recipe_step) wherever there is a TODO(workshop-step-2) marker:
1. In lib/services/chef_live_tools.dart, ensure showRecipeStep (FunctionDeclaration) is declared with recipeTitle, stepNumber, totalSteps, title, instruction, chefTip, imageQuery, and featuredTechnique.
2. In lib/services/live_ai_service.dart, attach tools: [Tool.functionDeclarations([showRecipeStep])] to liveGenerativeModel(...), handle LiveServerToolCall in _handleServerResponse() by calling await onToolCalls?.call(calls), and implement sendToolResponses() via session.sendToolResponse(responses).
3. In lib/features/cooking_session/bloc/cooking_session_cubit.dart, implement _executeToolCalls() and handle 'show_recipe_step' in _executeSingleTool() to parse RecipeStepData, emit CookingPhase.cookingStep + currentStep, and return {'status': 'rendered', 'stepNumber': step.stepNumber, 'totalSteps': step.totalSteps}.
Run flutter analyze && flutter test when done.
```

### Verify Checklist

- Start a session and say (or tap the quick-prompt chip) **"Show me step 1"** for *Bacalhau no Forno*.
- `CookingStepCard` **appears directly on screen** with the step badge, title, instruction, and chef tip while Chef Gemini narrates the step aloud.
- Say **"Next step"** (or tap **Next step**) — `show_recipe_step` fires again and updates the card to Step 2.

<aside class="negative">
<strong>Tool called, but Gemini went silent?</strong> Every <code>LiveServerToolCall</code> requires a matching <code>FunctionResponse</code> with the exact <code>id: call.id</code> sent via <code>session.sendToolResponse(responses)</code>. Without that response, Gemini waits indefinitely for tool completion.
</aside>

<aside class="positive">
<strong>Catch up anytime:</strong> <code>git stash && git checkout step-2-first-tool</code>
</aside>

## Step 3: Move into A2UI & Plug In the Full Catalog
Duration: 20:00

**Target checkpoint branch:** `step-3-a2ui`
**Primary files:** `lib/a2ui/chef_catalog.dart`, `lib/a2ui/chef_message_processor.dart`, `lib/services/live_ai_service.dart`, `lib/features/cooking_session/bloc/cooking_session_cubit.dart` (1-line switch)

### Goal
In Step 2, we hardcoded a single `CookingStepCard` inside `CookingSessionView`. That pattern doesn't scale once the AI needs to drive recipe carousels, interactive ingredient checklists, stacked technique spotlights, and completion cards. Now we move `CookingStepCard` into the **A2UI v1.0** `MessageProcessor` and unlock the full 5-component culinary catalog with **dual stacked surfaces** and **bidirectional touch-to-voice sync**.

<aside class="positive">
<strong>Pre-wired for speed (~60 lines total):</strong> The repetitive plumbing (<code>_upsertSingleComponent</code>, the other surface renderers, and <code>CookingSessionCubit</code>'s tool &amp; action routing) is already in place so you focus exclusively on the core A2UI concepts.
</aside>

### Why Dual Surfaces Matter

![A2UI v1.0 Dual Stacked Surfaces](assets/dual-surface-a2ui.svg)

1. **Hybrid A2UI Catalog** (`chef_catalog.dart`): Derive `basicCatalog()` with `chefCatalogId` so surfaces can mix standard v1.0 layout primitives (`List`, `Column`, `Row`, `Text`) with our 5 rich culinary components.
2. **Dual Surfaces** (`chef_message_processor.dart`):
   - `main_recipe_surface`: Recipe Ideas → Ingredients Board → Cooking Step → Completion.
   - `spotlight_surface`: Stacks on top when the user asks a mid-recipe culinary question (`answer_culinary_question`) without deleting `main_recipe_surface` or losing your active step.
   - **In-place data updates**: `UpdateDataModelMessage` on path `/ingredients` toggles checkmarks instantaneously without recreating the surface.
3. **Touch-to-Voice Sync** (`cooking_session_cubit.dart` — pre-wired):
   - **Local actions** (`toggle_ingredient`, `view_ingredients`, `reset_session`) update Cubit + A2UI immediately with zero network round-trip.
   - **Conversational actions** (`select_recipe`, `start_step_by_step`, `next_step`, `previous_step`, `ask_technique`, `return_to_recipe`, `finish_recipe`) forward a concise prompt via `_liveAiService.sendTextPrompt(prompt)` so Chef Gemini's voice stays in lockstep with your taps.

### Option A — Short Manual Edit (~60 lines)

#### 1. Derive the hybrid catalog in `lib/a2ui/chef_catalog.dart` (`TODO(workshop-step-3)`)

```dart
CatalogImplementation buildChefCatalog() {
  final base = basicCatalog();
  return base.derive(
    catalogId: chefCatalogId,
    instructions:
        'Chef Gemini culinary A2UI catalog. Compose surfaces using basic '
        'layout primitives (List, Column, Row, Card, Text, Button, Divider) '
        'and rich culinary components (RecipeIdeaCarousel, IngredientsBoard, '
        'CookingStepCard, TechniqueSpotlightCard, RecipeCompletionCard).',
    addComponents: [
      recipeIdeaCarouselComponent(),
      ingredientsBoardComponent(),
      cookingStepCardComponent(),
      techniqueSpotlightCardComponent(),
      recipeCompletionCardComponent(),
    ],
  );
}
```

#### 2. Wire the 4 core A2UI surface methods in `lib/a2ui/chef_message_processor.dart`

```dart
void updateIngredientsDataModel(List<IngredientItem> ingredients) {
  if (mainSurface == null) return;
  _processor.processMessages(
    UpdateDataModelMessage(
      version: _wireVersion,
      surfaceId: mainSurfaceId,
      path: '/ingredients',
      value: ingredients.map((e) => e.toJson()).toList(),
    ),
  );
}

void renderCookingStep({required String recipeTitle, required RecipeStepData step}) {
  removeSpotlightIfAny();
  _upsertSingleComponent(
    surfaceId: mainSurfaceId,
    component: const {
      'id': 'active_step_card',
      'component': 'CookingStepCard',
      'recipeTitle': {'@path': '/recipeTitle'},
      'step': {'@path': '/step'},
    },
    dataModel: {'recipeTitle': recipeTitle, 'step': step.toJson()},
  );
}

void renderTechniqueSpotlight({
  required TechniqueSpotlightData spotlight,
  required int pausedStepNumber,
  required String pausedStepTitle,
}) {
  _upsertSingleComponent(
    surfaceId: spotlightSurfaceId,
    component: const {
      'id': 'technique_spotlight_card',
      'component': 'TechniqueSpotlightCard',
      'spotlight': {'@path': '/spotlight'},
      'pausedStepNumber': {'@path': '/pausedStepNumber'},
      'pausedStepTitle': {'@path': '/pausedStepTitle'},
    },
    dataModel: {
      'spotlight': spotlight.toJson(),
      'pausedStepNumber': pausedStepNumber,
      'pausedStepTitle': pausedStepTitle,
    },
  );
}

void removeSpotlightIfAny() {
  if (spotlightSurface == null) return;
  _processor.processMessages(
    DeleteSurfaceMessage(version: _wireVersion, surfaceId: spotlightSurfaceId),
  );
  _bumpSurfaceVersion();
}
```

#### 3. Register all 6 tools in `lib/services/live_ai_service.dart`

```dart
tools: [
  Tool.functionDeclarations([
    showRecipeIdeas,
    showIngredients,
    showRecipeStep,
    answerCulinaryQuestion,
    returnToRecipe,
    finishRecipe,
  ]),
],
```

Update `_initialGreetingPrompt` so Chef Gemini calls `show_recipe_ideas` silently right after connecting:

```dart
const _initialGreetingPrompt =
    'The user just pressed the play button to start cooking! '
    'First, silently call `show_recipe_ideas` with 3 or 4 inspiring '
    'dishes so the cards appear on screen immediately. '
    'Then, once you receive the tool response, greet the user warmly in '
    'English with a Portuguese accent ("Olá!") and ask what they want to '
    'cook today.';
```

#### 4. Flip `CookingStepCard` into A2UI in `lib/features/cooking_session/bloc/cooking_session_cubit.dart`

Add the single line at `TODO(workshop-step-3)` inside `_showCookingStep(...)`:

```dart
_messageProcessor.renderCookingStep(recipeTitle: title, step: step);
```

### Option B — AI Agent Prompt

```text
Read AGENTS.md, lib/a2ui/chef_catalog.dart, lib/a2ui/chef_message_processor.dart, lib/services/live_ai_service.dart, and lib/features/cooking_session/bloc/cooking_session_cubit.dart.
Implement Step 3 (A2UI Dual Surfaces & Full Catalog) wherever there is a TODO(workshop-step-3) marker:
1. In lib/a2ui/chef_catalog.dart, return CatalogImplementation from buildChefCatalog() by deriving basicCatalog() with chefCatalogId and adding all 5 component factory calls (recipeIdeaCarouselComponent(), ingredientsBoardComponent(), cookingStepCardComponent(), techniqueSpotlightCardComponent(), recipeCompletionCardComponent()).
2. In lib/a2ui/chef_message_processor.dart, implement updateIngredientsDataModel (UpdateDataModelMessage on '/ingredients'), renderCookingStep (on mainSurfaceId), renderTechniqueSpotlight (on spotlightSurfaceId without deleting mainSurfaceId), and removeSpotlightIfAny (DeleteSurfaceMessage + _bumpSurfaceVersion()).
3. In lib/services/live_ai_service.dart, register all 6 FunctionDeclaration tools from chef_live_tools.dart and update _initialGreetingPrompt to call show_recipe_ideas on startup.
4. In lib/features/cooking_session/bloc/cooking_session_cubit.dart, call _messageProcessor.renderCookingStep(recipeTitle: title, step: step); inside _showCookingStep().
Run flutter analyze && flutter test when done.
```

### Verify Checklist

- Start a session — interactive **Recipe Idea** cards appear automatically on `main_recipe_surface`.
- **Tap** a recipe card — Chef Gemini responds aloud and transitions the surface to the **Ingredients Board**.
- **Tap** an ingredient — its checkbox toggles instantaneously in-place (`UpdateDataModelMessage`, zero voice round-trip).
- Tap **Start step-by-step cooking**, then ask (or tap the quick-prompt chip) **"Why desalt cod?"** — the **Chef Spotlight** card stacks on top (`spotlight_surface`) while Step 1 remains preserved underneath.
- Tap **Back to Step 1** — the spotlight closes (`DeleteSurfaceMessage`) and Chef Gemini resumes guiding your step.

<aside class="negative">
<strong>Compile error in <code>chef_catalog.dart</code>?</strong> Make sure <code>buildChefCatalog()</code> returns <code>CatalogImplementation</code> (not <code>Catalog&lt;ComponentImplementation&gt;</code>) and invokes each component builder with parentheses — e.g. <code>cookingStepCardComponent()</code>.
</aside>

<aside class="positive">
<strong>Catch up anytime:</strong> <code>git stash && git checkout step-3-a2ui</code>
</aside>

## Step 4: Live Vision & Google Search Grounding
Duration: 13:00

**Target checkpoint branch:** `step-4-vision-grounding` • **Primary file:** `lib/services/live_ai_service.dart`

### Goal
Unlock two real-time multimodal superpowers directly inside `LiveAiService`:
1. **Live Vision**: Stream periodic JPEG frames from the user's webcam over the active WebSocket (`sendVideoRealtime`) so Chef Gemini can inspect ingredients, cookware, or knife cuts live.
2. **Google Search Grounding**: Attach `Tool.googleSearch()` directly alongside `Tool.functionDeclarations([...])` so Gemini Live grounds culinary science, safe internal temperatures, and authentic recipe ratios in live Google Search results automatically.

### Option A — Short Manual Edit

Open `lib/services/live_ai_service.dart` and complete the `TODO(workshop-step-4)` markers:

#### 1. Add `Tool.googleSearch()` to `liveGenerativeModel(...)`

```dart
tools: [
  Tool.functionDeclarations([
    showRecipeIdeas,
    showIngredients,
    showRecipeStep,
    answerCulinaryQuestion,
    returnToRecipe,
    finishRecipe,
  ]),
  Tool.googleSearch(),
],
```

#### 2. Stream webcam JPEG frames in `setCameraEnabled()`

```dart
Future<String?> setCameraEnabled(bool enabled) async {
  if (!enabled) {
    await camera.stop();
    return null;
  }

  final errorMessage = await camera.start(
    onFrameCaptured: (bytes) async {
      await _session?.sendVideoRealtime(InlineDataPart('image/jpeg', bytes));
    },
  );
  if (errorMessage != null) return errorMessage;

  final session = _session;
  if (session != null) {
    unawaited(session.sendTextRealtime(_cameraEnabledPrompt));
  }
  return null;
}
```

### Option B — AI Agent Prompt

```text
Read AGENTS.md and lib/services/live_ai_service.dart.
Implement Step 4 (Live Vision & Google Search Grounding) wherever there is a TODO(workshop-step-4) marker in lib/services/live_ai_service.dart:
1. Add Tool.googleSearch() alongside Tool.functionDeclarations([...]) in liveGenerativeModel(...).
2. Implement setCameraEnabled(bool enabled) using camera.start(...) to stream JPEG bytes via _session?.sendVideoRealtime(InlineDataPart('image/jpeg', bytes)), and send _cameraEnabledPrompt via sendTextRealtime(...) when the camera activates.
Run flutter analyze && flutter test when done.
```

### Verify Checklist

- Toggle the **Camera** button in `VoiceHud` — Chrome requests webcam permission and the camera button highlights active.
- Hold an ingredient, mug, or kitchen tool up to the camera and ask *"What am I holding?"* — Chef Gemini describes it aloud.
- Ask a factual cooking question (e.g., *"What internal temperature should cod reach when baked?"*) — Chef Gemini answers accurately with live Google Search grounding.

<aside class="negative">
<strong>Camera permission blocked or already in use?</strong> Make sure another video app isn't holding the webcam, and confirm you're running on <code>http://localhost:8080</code> (secure context required for <code>getUserMedia</code> in Chrome).
</aside>

<aside class="positive">
<strong>Catch up anytime:</strong> <code>git stash && git checkout step-4-vision-grounding</code>
</aside>

## Step 5 (Bonus): AI Image Generation
Duration: 00:00

<aside class="positive">
<strong>Optional Bonus (~10 min):</strong> Finished early or exploring after the workshop? Wire live AI food photography with <code>gemini-3.1-flash-lite-image</code>. Your app already works cleanly without this step using styled culinary placeholders.
</aside>

**Target checkpoint branch:** `step-5-complete` (`main`) • **Primary file:** `lib/services/image_generation_service.dart`

### Goal
Upgrade Chef Gemini's culinary placeholders into live **AI-generated food photography** using Firebase AI Logic's `gemini-3.1-flash-lite-image` model — generating dish photos, ingredient thumbnails, step visuals, and technique illustrations on the fly with in-memory `ValueNotifier<ResolvedImage>` caching and graceful quota fallback.

### Option A — Short Manual Edit

Open `lib/services/image_generation_service.dart` and complete the `TODO(workshop-step-5)` markers:

#### 1. Initialize the image model in `_getImageModel()`

```dart
GenerativeModel? _getImageModel() {
  if (_imageModel != null) return _imageModel;
  if (Firebase.apps.isEmpty) return null;
  _imageModel = FirebaseAI.googleAI(useLimitedUseAppCheckTokens: true).generativeModel(
    model: imageModelName,
    generationConfig: GenerationConfig(
      responseModalities: [ResponseModalities.image, ResponseModalities.text],
    ),
  );
  return _imageModel;
}
```

#### 2. Generate images with quota protection in `_callImageModel()`

```dart
Future<ResolvedImage?> _callImageModel(String query, {required String category}) async {
  if (_quotaExhausted) return null;
  final model = _getImageModel();
  if (model == null) return null;

  try {
    final prompt = buildImagePrompt(query, category: category);
    final response = await model.generateContent([Content.text(prompt)]);
    final inlinePart = response.inlineDataParts
        .where((part) => part.mimeType.startsWith('image/'))
        .firstOrNull;
    if (inlinePart != null && inlinePart.bytes.isNotEmpty) {
      return ResolvedImage(
        query: query,
        source: ResolvedImageSource.aiGenerated,
        bytes: inlinePart.bytes,
      );
    }
  } catch (e, st) {
    final msg = e.toString();
    if (msg.contains('limit: 0') ||
        msg.contains('RESOURCE_EXHAUSTED') ||
        msg.contains('quota') ||
        msg.contains('no longer available')) {
      _quotaExhausted = true;
    }
    dev.log('AI image generation failed for "$query"', error: e, stackTrace: st);
  }
  return null;
}
```

### Option B — AI Agent Prompt

```text
Read AGENTS.md and lib/services/image_generation_service.dart.
Implement Step 5 (Bonus — AI Image Generation) wherever there is a TODO(workshop-step-5) marker in lib/services/image_generation_service.dart:
1. In _getImageModel(), initialize a GenerativeModel via FirebaseAI.googleAI(useLimitedUseAppCheckTokens: true).generativeModel(model: imageModelName, generationConfig: GenerationConfig(responseModalities: [ResponseModalities.image, ResponseModalities.text])).
2. In _callImageModel(), build the prompt via buildImagePrompt(query, category: category), call model.generateContent([Content.text(prompt)]), extract the first image/* InlineDataPart, and return ResolvedImage(query: query, source: ResolvedImageSource.aiGenerated, bytes: inlinePart.bytes).
3. Guard against quota errors (RESOURCE_EXHAUSTED, limit: 0, quota, no longer available) by setting _quotaExhausted = true and returning null.
Run flutter analyze && flutter test when done.
```

### Verify Checklist

- Start a session — recipe cards transition from placeholders into fresh AI-generated photography of each dish.
- Select a recipe — ingredient thumbnails and cooking step photos generate automatically and stay cached if you navigate back.
- Ask a culinary question — the Chef Spotlight card generates an editorial instructional photograph of the technique.

<aside class="positive">
<strong>Jump to the finished app:</strong> <code>git stash && git checkout step-5-complete</code>
</aside>

## Wrap-Up & Production Tips
Duration: 12:00

Congratulations — you just built **Chef Gemini**, a real-time multimodal voice, vision, tool-calling, A2UI, and AI-image Flutter Web application!

### Taking Chef Gemini to Production

Before shipping a Gemini Live + Firebase AI Logic app to real users, apply these production hardening practices:

- **Enforce Firebase App Check & never ship debug tokens**: Use **Play Integrity** (Android), **App Attest** (Apple), and **reCAPTCHA Enterprise** (Web) in production, and always revoke temporary workshop debug tokens immediately after an event.
- **Keep limited-use App Check tokens enabled** (`useLimitedUseAppCheckTokens: true`): Protects high-value Live API and image generation endpoints against replay attacks.
- **Prevent double-speaking around tool calls**: If your production Live API app ever speaks both before and after a tool call, track whether audio already emitted in the current turn (`alreadySpokeInTurn`) and return a `voiceDirective` field inside your `FunctionResponse` telling the model whether to narrate or stay silent.
- **Stop idle WebSocket sessions**: Always close `LiveSession` when a user leaves the cooking screen or backgrounds the app so you don't hold open WebSockets or consume quota unnecessarily.

### Final Verification Command

Run the full static analysis, unit/widget test suite, and Web production build to confirm everything is green:

```bash
flutter analyze && flutter test && flutter build web --no-pub
```

<aside class="positive">
<strong>Bom apetite!</strong> Thank you for building with Flutter, Firebase AI Logic, Gemini Live, and A2UI.
</aside>
