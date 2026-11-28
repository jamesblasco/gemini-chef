# Facilitator Runbook — Chef Gemini (90-Minute Workshop)

## 1. Pre-Workshop Checklist (Day Before / 30 Min Before)

- [ ] **Create a dedicated temporary App Check Debug Token**:
  1. Open **Firebase Console → Project `chef-gemini-ai-2026` → App Check → Apps → Web app → Manage debug tokens**.
  2. Click **Add debug token**, name it e.g. `workshop-YYYY-MM-DD`, and copy the generated UUID.
  3. Put the UUID on a single slide or shared paste/QR code for the room (never commit `workshop.env.json` to Git).
- [ ] **Verify Gemini API quota & billing**:
  - Open [Google AI Studio Projects](https://ai.studio/projects) for `chef-gemini-ai-2026` and confirm credits / rate limits can handle concurrent Live sessions for your room size.
  - Remind attendees to **Stop** their session when not actively testing (keeps room audio clean and saves concurrent WebSocket quota).
- [ ] **Dry-run on venue Wi-Fi**:
  - Copy `workshop.env.example.json` to `workshop.env.json`, paste the token, run `flutter run -d chrome --web-port=8080 --dart-define-from-file=workshop.env.json`, and verify WebSocket (`wss://`) to Gemini Live is not blocked.
  - Confirm headphones / speaker output, mic mute, and text-prompt fallback work cleanly.
- [ ] **Verify all branches exist & pass** (after carving branches):
  - `step-0-starter`, `step-1-live-voice`, `step-2-first-tool`, `step-3-a2ui`, `step-4-vision-grounding`, `step-5-complete`, `main`.

---

## 2. Minute-by-Minute Pacing & Fast-Forward Triggers

| Block | Time | Activity | Fast-Forward Trigger |
|---|---|---|---|
| **Intro & Setup** | 00–15 | Live demo of finished Chef Gemini (2 min). Everyone clones, checks out `step-0-starter`, saves `workshop.env.json` once, and runs in Chrome on `:8080`. Remind the room: **headphones on, or Mute + quick-prompt chips**, and press **Stop** when not testing. | At **00:15**, anyone still fighting `flutter pub get` or SDK version pairs with a neighbor. |
| **Step 1: 1-on-1 Live Voice** | 15–30 | Explain `LiveAiService`, `MicrophoneController`, `SpeakerController`, `ActivityHandling.interrupt`, and point out the pre-wired deadlock-free `stopSession()`. Pure 1-on-1 voice conversation (~45 lines, no tools yet). | At **00:30**, announce `git stash && git checkout step-1-live-voice`. |
| **Step 2: First Tool Call** | 30–45 | Declare **one tool** (`show_recipe_step`), wire `LiveServerToolCall` → `sendToolResponses`, and see `CookingStepCard` render directly on screen! | At **00:45**, announce `git stash && git checkout step-2-first-tool`. |
| **Step 3: Move into A2UI & Full Catalog** | 45–65 | Show why 1 hardcoded card doesn't scale: derive `buildChefCatalog()`, implement the 4 core A2UI surface methods (`updateIngredientsDataModel`, `renderCookingStep`, `renderTechniqueSpotlight`, `removeSpotlightIfAny`), register all 6 tools, and flip the 1-line A2UI render call (~60 lines total). | At **00:65**, announce `git stash && git checkout step-3-a2ui`. |
| **Step 4: Vision & Grounding** | 65–78 | Wire `CameraController` → `sendVideoRealtime` JPEG frames and attach `Tool.googleSearch()` directly to `liveGenerativeModel` (~18 lines). | At **00:78**, wrap up (`git checkout step-4-vision-grounding`). |
| **Step 5 (Bonus): AI Images** | Bonus | Optional fast-finisher / take-home step: wire `ImageGenerationService` (`gemini-3.1-flash-lite-image`) so placeholders become live AI food photography. | Demo live during wrap-up (`git checkout step-5-complete`). |
| **Wrap-Up & Q&A** | 78–90 | Live Step 5 demo + production tips: App Check enforcement, `useLimitedUseAppCheckTokens: true`, revoking debug tokens, anti-double-speak (`alreadySpokeInTurn` / `voiceDirective`), Q&A. | Hard stop at **00:90**. |

---

## 3. Common Attendee Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| **Missing token banner on launch** or **403 / App Check failed** | `workshop.env.json` missing or placeholder not replaced | Copy `workshop.env.example.json` to `workshop.env.json`, paste the UUID with no extra spaces, and relaunch. |
| **No sound from Chef Gemini in Chrome** | Browser autoplay policy blocks WebAudio/SoLoud until a user gesture, or `init_soloud.js` failed to load | Ensure user clicked **Play**. Hard-refresh (`Cmd/Ctrl + Shift + R`) and check DevTools Console for `init_soloud.js`. |
| **Mic permission denied / keeps asking** | Chrome origin changed port on restart | Always pass `--web-port=8080` so `http://localhost:8080` retains granted permissions. |
| **Echo / noisy room / no headphones** | Laptop speakers feeding back into mic or loud venue | Tap **Mute** in `VoiceHud` and use the built-in **text bar & quick-prompt chips**! |
| **Session disconnects / "prepayment credits are depleted"** | Quota or rate limit reached on shared project | Ask attendees to stop idle sessions; top up or switch tier in [AI Studio](https://ai.studio/projects). |
| **AI agent uses `google_generative_ai` or `firebase_vertexai`** | Agent didn't read `AGENTS.md` | Tell the agent explicitly: *"Read `AGENTS.md` first and only use `package:firebase_ai/firebase_ai.dart`."* |

---

## 4. Post-Workshop Cleanup (Immediately After!)

- [ ] **Revoke the temporary App Check debug token** (`workshop-YYYY-MM-DD`) in **Firebase Console → App Check → Apps → Web app → Manage debug tokens**.
- [ ] Verify no debug token was accidentally committed (`git log -p -S "APP_CHECK_DEBUG_TOKEN"`).

---

## 5. Branch-Carving Blueprint (`step-0-starter` → `step-5-complete`)

Carve **backward** from `main` (which is the complete Step 5 app) so every branch compiles cleanly with `flutter analyze`, `flutter test`, and `flutter run -d chrome`.

### Recommended Git Sequence

```bash
# 1. Commit everything to main
git add .
git commit -m "Prepare simplified Chef Gemini workshop (complete Step 5)"

# 2. Branch step-5-complete directly from main
git branch step-5-complete main

# 3. Create step-4-vision-grounding from step-5-complete (stub Step 5 AI image generation)
git checkout -b step-4-vision-grounding step-5-complete

# 4. Create step-3-a2ui from step-4-vision-grounding (stub Step 4 vision & Google Search)
git checkout -b step-3-a2ui step-4-vision-grounding

# 5. Create step-2-first-tool from step-3-a2ui (stub Step 3 A2UI surfaces & remaining 5 tools; keep show_recipe_step rendering CookingStepCard directly!)
git checkout -b step-2-first-tool step-3-a2ui

# 6. Create step-1-live-voice from step-2-first-tool (stub Step 2 show_recipe_step tool calling; pure 1-on-1 voice)
git checkout -b step-1-live-voice step-2-first-tool

# 7. Create step-0-starter from step-1-live-voice (stub Step 1 Live API voice & barge-in)
git checkout -b step-0-starter step-1-live-voice

# 8. Return to main
git checkout main
```

### Exact Stubbing Map per Branch

#### Creating `step-4-vision-grounding` (remove Bonus Step 5 — AI Image Generation)
- `lib/services/image_generation_service.dart`:
  - Stub `_getImageModel()` and `_callImageModel(...)` to return `null` with `// TODO(workshop-step-5)` so all cards render clean culinary placeholders.

#### Creating `step-3-a2ui` (remove Step 4 — Live Vision & Search Grounding)
- `lib/services/live_ai_service.dart`:
  - Remove `Tool.googleSearch()` from `tools: [...]` with `// TODO(workshop-step-4)`.
  - Stub `setCameraEnabled(bool enabled)` with `// TODO(workshop-step-4)` returning `'Camera vision not wired yet (Step 4)'`.

#### Creating `step-2-first-tool` (remove Step 3 — A2UI Surfaces & Remaining 5 Tools)
- `lib/a2ui/chef_catalog.dart`:
  - Return `basicCatalog()` with `// TODO(workshop-step-3)`.
- `lib/a2ui/chef_message_processor.dart`:
  - Keep `_upsertSingleComponent`, `renderRecipeIdeas`, `renderIngredientsBoard`, and `renderRecipeCompleted` pre-wired; stub only the 4 core A2UI methods (`updateIngredientsDataModel`, `renderCookingStep`, `renderTechniqueSpotlight`, `removeSpotlightIfAny`) with `// TODO(workshop-step-3)`.
- `lib/services/live_ai_service.dart`:
  - Keep **only** `Tool.functionDeclarations([showRecipeStep])` (mark remaining 5 tools with `// TODO(workshop-step-3)`).
  - Simplify `_initialGreetingPrompt` to greet the user and offer to guide them step-by-step using `show_recipe_step`.
- `lib/features/cooking_session/bloc/cooking_session_cubit.dart`:
  - Keep all tool handlers and `_onUiAction` pre-wired so Step 3 stays tiny; in `_showCookingStep()`, comment out `_messageProcessor.renderCookingStep(...)` with `// TODO(workshop-step-3)` so `CookingSessionView` renders `CookingStepCard` directly!

#### Creating `step-1-live-voice` (remove Step 2 — First Tool Call)
- `lib/services/live_ai_service.dart`:
  - Remove `tools: [...]` from `liveGenerativeModel(...)`, remove the `LiveServerToolCall` branch in `_handleServerResponse(...)`, and stub `sendToolResponses(...)` with `// TODO(workshop-step-2)`.
  - Simplify `_initialGreetingPrompt` to a warm 1-on-1 voice greeting.
- `lib/features/cooking_session/bloc/cooking_session_cubit.dart`:
  - Stub `_executeToolCalls(...)` and `_executeSingleTool(...)` with `// TODO(workshop-step-2)`.

#### Creating `step-0-starter` (remove Step 1 — 1-on-1 Live Voice & Barge-In)
- `lib/services/live_ai_service.dart`:
  - Keep `stopSession()` and `_handleServerClosed()` pre-wired (deadlock-free shutdown is already implemented and commented to inspect).
  - Stub `startSession()` and `_handleServerResponse()` with `// TODO(workshop-step-1)`.
  - In `startSession()`, call `onError?.call(message: 'Complete Step 1 (workshop/01-live-voice.md) to connect to Gemini Live!', returnToIdle: true)`.
