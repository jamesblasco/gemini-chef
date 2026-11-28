# Step 5 (Bonus) — AI Image Generation

**Target checkpoint branch:** `step-5-complete` (matches `main`)  
**Primary file:** `lib/services/image_generation_service.dart`

## Goal

Upgrade Chef Gemini's styled culinary placeholders into live **AI-generated food photography** using Firebase AI Logic's `gemini-3.1-flash-lite-image` model — generating dish photos, ingredient thumbnails, step visuals, and technique illustrations on the fly with in-memory caching.

---

## Option A — Short Manual Edit

Open `lib/services/image_generation_service.dart` and fill in the `TODO(workshop-step-5)` markers:

1. In `_getImageModel()`:
   ```dart
   _imageModel = FirebaseAI.googleAI(useLimitedUseAppCheckTokens: true).generativeModel(
     model: imageModelName,
     generationConfig: GenerationConfig(
       responseModalities: [ResponseModalities.image, ResponseModalities.text],
     ),
   );
   ```
2. In `_callImageModel()`:
   ```dart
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
   ```

---

## Option B — AI Agent Prompt

> Read `AGENTS.md` and `lib/services/image_generation_service.dart`.
> Implement Step 5 (Bonus — AI Image Generation) wherever there is a `TODO(workshop-step-5)` marker in `lib/services/image_generation_service.dart`:
> 1. In `_getImageModel()`, initialize a `GenerativeModel` via `FirebaseAI.googleAI(useLimitedUseAppCheckTokens: true).generativeModel(model: imageModelName, generationConfig: GenerationConfig(responseModalities: [ResponseModalities.image, ResponseModalities.text]))`.
> 2. In `_callImageModel()`, build the prompt via `buildImagePrompt(query, category: category)`, call `model.generateContent([Content.text(prompt)])`, extract the first `image/*` `InlineDataPart`, and return `ResolvedImage(query: query, source: ResolvedImageSource.aiGenerated, bytes: inlinePart.bytes)`.
> 3. Guard against quota errors (`RESOURCE_EXHAUSTED`, `limit: 0`, `quota`) by setting `_quotaExhausted = true` and returning `null`.
> Run `flutter analyze && flutter test` when done.

---

## Verify Checklist

- [ ] Start a session — recipe cards fill in with fresh AI-generated photography of each dish.
- [ ] Select a recipe — ingredient thumbnails and cooking step photos generate automatically and stay cached if you navigate back.
- [ ] Ask a culinary question — the Chef Spotlight card generates an instructional illustration of the technique.

> **Quota resilience:** If the shared workshop project hits an image quota limit (`RESOURCE_EXHAUSTED` or `limit: 0`), `_quotaExhausted` trips automatically and `ChefImage` falls back cleanly to styled culinary placeholders with zero UI errors.

Congratulations — you've built the complete **Chef Gemini** multimodal app!
