# Step 5 (Bonus) — AI Image Generation

**Target checkpoint branch:** `step-5-complete` (matches `main`)  
**Primary file:** `lib/services/image_generation_service.dart`

## Goal

Upgrade Chef Gemini's styled culinary placeholders into live **AI-generated food photography** using Firebase AI Logic's `gemini-3.1-flash-lite-image` model — generating dish photos, ingredient thumbnails, step visuals, and technique illustrations on the fly with `Future<Uint8List?>` caching.

---

## Option A — Short Manual Edit (~25 lines)

Open `lib/services/image_generation_service.dart` and implement `_generate()` at `TODO(workshop-step-5)`:

```dart
Future<Uint8List?> _generate(String query, {required String category}) async {
  if (_quotaExhausted || Firebase.apps.isEmpty) return null;

  _model ??= FirebaseAI.googleAI(useLimitedUseAppCheckTokens: true).generativeModel(
    model: imageModelName,
    generationConfig: GenerationConfig(
      responseModalities: [ResponseModalities.image, ResponseModalities.text],
    ),
  );

  try {
    final prompt = buildImagePrompt(query, category: category);
    final response = await _model!.generateContent([Content.text(prompt)]);
    final part = response.inlineDataParts
        .where((p) => p.mimeType.startsWith('image/'))
        .firstOrNull;
    return (part != null && part.bytes.isNotEmpty) ? part.bytes : null;
  } catch (e, st) {
    final msg = e.toString();
    if (msg.contains('limit: 0') ||
        msg.contains('RESOURCE_EXHAUSTED') ||
        msg.contains('quota') ||
        msg.contains('no longer available')) {
      _quotaExhausted = true;
    }
    dev.log('AI image generation failed for "$query"', error: e, stackTrace: st);
    return null;
  }
}
```

---

## Option B — AI Agent Prompt

> Read `AGENTS.md` and `lib/services/image_generation_service.dart`.
> Implement Step 5 (Bonus — AI Image Generation) at `TODO(workshop-step-5)` inside `_generate()` in `lib/services/image_generation_service.dart`:
> 1. Lazily initialize `_model` via `FirebaseAI.googleAI(useLimitedUseAppCheckTokens: true).generativeModel(model: imageModelName, generationConfig: GenerationConfig(responseModalities: [ResponseModalities.image, ResponseModalities.text]))`.
> 2. Build the prompt with `buildImagePrompt(query, category: category)`, call `_model!.generateContent([Content.text(prompt)])`, and return the first `image/*` `InlineDataPart` bytes (or `null`).
> 3. Guard against quota errors (`RESOURCE_EXHAUSTED`, `limit: 0`, `quota`, `no longer available`) by setting `_quotaExhausted = true` and returning `null`.
> Run `flutter analyze && flutter test` when done.

---

## Verify Checklist

- [ ] Start a session — recipe cards fill in with fresh AI-generated photography of each dish.
- [ ] Select a recipe — ingredient thumbnails and cooking step photos generate automatically and stay cached if you navigate back.
- [ ] Ask a culinary question — the Chef Spotlight card generates an instructional illustration of the technique.

> **Quota resilience:** If the shared workshop project hits an image quota limit (`RESOURCE_EXHAUSTED` or `limit: 0`), `_quotaExhausted` trips automatically and `ChefImage` falls back cleanly to styled culinary placeholders with zero UI errors.

Congratulations — you've built the complete **Chef Gemini** multimodal app!
