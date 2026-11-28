# Step 3 — Move into A2UI & Plug In the Full Catalog (45–65 min)

**Target checkpoint branch:** `step-3-a2ui`  
**Primary files:**
- `lib/a2ui/chef_catalog.dart`
- `lib/a2ui/chef_message_processor.dart`
- `lib/services/live_ai_service.dart`
- `lib/features/cooking_session/bloc/cooking_session_cubit.dart` (1-line switch!)

## Goal

In Step 2 we rendered a single `CookingStepCard` directly in Flutter. Now we **move that step into the A2UI v1.0 `MessageProcessor`** and unlock the full culinary catalog — giving Chef Gemini **5 dynamic components**, **dual stacked surfaces** (`main_recipe_surface` + `spotlight_surface`), **in-place data-model updates**, and **bidirectional touch-to-voice sync**.

> **Pre-wired for speed:** The repetitive plumbing (`_upsertSingleComponent`, the other surface renderers, and `CookingSessionCubit`'s tool/action routing) is already in place so you only write the **core A2UI concepts** (~60 lines total).

---

## Key Concepts

1. **Hybrid A2UI Catalog (`chef_catalog.dart`)**:
   - Start from `basicCatalog()` and call `.derive(catalogId: chefCatalogId, addComponents: [...])` to register all 5 culinary components alongside standard v1.0 layout primitives.
2. **Dual Surfaces (`chef_message_processor.dart`)**:
   - `main_recipe_surface`: Recipe Ideas → Ingredients Board → Cooking Step → Completion.
   - `spotlight_surface`: Stacks on top when the user asks a culinary question (`answer_culinary_question`), preserving the active cooking step underneath.
   - `UpdateDataModelMessage` on `/ingredients` toggles checkmarks in-place without recreating the surface.
3. **Touch-to-Voice Sync (`cooking_session_cubit.dart` — already pre-wired!)**:
   - Skim `_onUiAction()` and `_promptForUiAction()` in `cooking_session_cubit.dart` to see how local actions (`toggle_ingredient`) update in-place while conversational actions (`select_recipe`, `next_step`) forward a prompt to Gemini Live.

---

## Option A — Short Manual Edit (~60 lines)

1. In `lib/a2ui/chef_catalog.dart` (`TODO(workshop-step-3)`), derive the hybrid catalog:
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
2. In `lib/a2ui/chef_message_processor.dart` (`TODO(workshop-step-3)`), implement the 4 core A2UI surface methods:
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
3. In `lib/services/live_ai_service.dart` (`TODO(workshop-step-3)`), register all 6 tools and update `_initialGreetingPrompt`:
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
   ```dart
   const _initialGreetingPrompt =
       'The user just pressed the play button to start cooking! '
       'First, silently call `show_recipe_ideas` with 3 or 4 inspiring '
       'dishes so the cards appear on screen immediately. '
       'Then, once you receive the tool response, greet the user warmly in '
       'English with a Portuguese accent ("Olá!") and ask what they want to '
       'cook today.';
   ```
4. In `lib/features/cooking_session/bloc/cooking_session_cubit.dart` (`TODO(workshop-step-3)`), add the single line inside `_showCookingStep(...)` to render the step via A2UI:
   ```dart
   _messageProcessor.renderCookingStep(recipeTitle: title, step: step);
   ```

---

## Option B — AI Agent Prompt

> Read `AGENTS.md`, `lib/a2ui/chef_catalog.dart`, `lib/a2ui/chef_message_processor.dart`, `lib/services/live_ai_service.dart`, and `lib/features/cooking_session/bloc/cooking_session_cubit.dart`.
> Implement Step 3 (A2UI Dual Surfaces & Full Catalog) wherever there is a `TODO(workshop-step-3)` marker:
> 1. In `lib/a2ui/chef_catalog.dart`, return `CatalogImplementation` from `buildChefCatalog()` by deriving `basicCatalog()` with `chefCatalogId` and adding all 5 component factory calls (`recipeIdeaCarouselComponent()`, `ingredientsBoardComponent()`, `cookingStepCardComponent()`, `techniqueSpotlightCardComponent()`, `recipeCompletionCardComponent()`).
> 2. In `lib/a2ui/chef_message_processor.dart`, implement `updateIngredientsDataModel` (`UpdateDataModelMessage` on `'/ingredients'`), `renderCookingStep` (on `mainSurfaceId`), `renderTechniqueSpotlight` (on `spotlightSurfaceId` without deleting `mainSurfaceId`), and `removeSpotlightIfAny` (`DeleteSurfaceMessage` + `_bumpSurfaceVersion()`).
> 3. In `lib/services/live_ai_service.dart`, register all 6 `FunctionDeclaration` tools from `chef_live_tools.dart` and update `_initialGreetingPrompt` to call `show_recipe_ideas` on startup.
> 4. In `lib/features/cooking_session/bloc/cooking_session_cubit.dart`, call `_messageProcessor.renderCookingStep(recipeTitle: title, step: step);` inside `_showCookingStep()`.
> Run `flutter analyze && flutter test` when done.

---

## Verify Checklist

- [ ] Start a session — interactive **Recipe Idea** cards appear automatically via A2UI `main_recipe_surface`.
- [ ] **Tap** a recipe card — Chef Gemini responds aloud and transitions the surface to the **Ingredients Board**.
- [ ] **Tap** an ingredient — the checkbox toggles instantly in-place (`UpdateDataModelMessage`, no voice round-trip).
- [ ] Tap **Start step-by-step cooking**, then ask (or tap the quick-prompt chip) **"Why desalt cod?"** — the **Chef Spotlight** card stacks on top (`spotlight_surface`) while Step 1 stays preserved underneath.
- [ ] Tap **Back to Step 1** — the spotlight closes and Chef Gemini resumes guiding your step.

Stuck? Run `git stash && git checkout step-3-a2ui`.  
Ready? Continue to [Step 4 — Live Vision & Search Grounding](04-vision-and-grounding.md).
