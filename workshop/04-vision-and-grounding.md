# Step 4 — Live Vision & Google Search Grounding (68–80 min)

**Target checkpoint branch:** `step-4-vision-grounding`  
**Primary file:** `lib/services/live_ai_service.dart`

## Goal

Add two multimodal superpowers directly inside `LiveAiService`:
1. **Live Vision**: Stream periodic JPEG frames from the user's webcam into the active Gemini Live session so Chef Gemini can see ingredients, pans, or knife cuts in real time.
2. **Google Search Grounding**: Attach `Tool.googleSearch()` directly alongside your function declarations in `liveGenerativeModel(...)` so Gemini Live grounds its answers in live web knowledge automatically.

---

## Option A — Short Manual Edit

Open `lib/services/live_ai_service.dart` and fill in the `TODO(workshop-step-4)` markers:

1. Add `Tool.googleSearch()` to `tools:` inside `liveGenerativeModel(...)`:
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
2. Implement `setCameraEnabled(bool enabled)`:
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

---

## Option B — AI Agent Prompt

> Read `AGENTS.md` and `lib/services/live_ai_service.dart`.
> Implement Step 4 (Live Vision & Google Search Grounding) wherever there is a `TODO(workshop-step-4)` marker in `lib/services/live_ai_service.dart`:
> 1. Add `Tool.googleSearch()` alongside `Tool.functionDeclarations([...])` in `liveGenerativeModel(...)`.
> 2. Implement `setCameraEnabled(bool enabled)` using `camera.start(...)` to stream JPEG bytes via `_session?.sendVideoRealtime(InlineDataPart('image/jpeg', bytes))`, and send `_cameraEnabledPrompt` via `sendTextRealtime(...)` when the camera activates.
> Run `flutter analyze && flutter test` when done.

---

## Verify Checklist

- [ ] Toggle the **Camera** button in `VoiceHud` — Chrome asks for webcam permission and the camera icon turns green.
- [ ] Hold an ingredient or kitchen item up to the camera and ask (by voice or text bar) *"What am I holding?"* — Chef Gemini describes it aloud.
- [ ] Ask a specific culinary fact or temperature question (e.g., *"What internal temperature should cod reach when baked?"*) — Chef Gemini answers accurately with live Google Search grounding.

> **Troubleshooting:** If the webcam fails to start, close any other app using your camera and confirm you're running on `http://localhost:8080` (Chrome requires a secure context for `getUserMedia`).

Stuck? Run `git stash && git checkout step-4-vision-grounding`.  
Have extra time? Continue to [Step 5 (Bonus) — AI Image Generation](05-ai-images.md)!
