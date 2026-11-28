# Step 3 — Move into A2UI & Plug In the Full Catalog (42–68 min)

**Target checkpoint branch:** `step-3-a2ui`  
**Primary files:**
- `lib/a2ui/chef_catalog.dart`
- `lib/a2ui/chef_message_processor.dart`
- `lib/services/live_ai_service.dart`
- `lib/features/cooking_session/bloc/cooking_session_cubit.dart`

## Goal

In Step 2 we rendered a single `CookingStepCard` directly in Flutter. Now we **move that step into the A2UI v1.0 `MessageProcessor`** and plug in the rest of the culinary catalog — giving Chef Gemini **5 dynamic components**, **dual stacked surfaces** (`main_recipe_surface` + `spotlight_surface`), **in-place data-model updates**, and **bidirectional touch-to-voice sync**.

---

## Key Concepts

1. **Hybrid A2UI Catalog (`chef_catalog.dart`)**:
   - Start from `basicCatalog()` and call `.derive(catalogId: chefCatalogId, addComponents: [...])` to register `CookingStepCard` alongside `RecipeIdeaCarousel`, `IngredientsBoard`, `TechniqueSpotlightCard`, and `RecipeCompletionCard`.
2. **Dual Surfaces (`chef_message_processor.dart`)**:
   - `main_recipe_surface`: Recipe Ideas → Ingredients Board → Cooking Step → Completion.
   - `spotlight_surface`: Stacks on top when the user asks a culinary question (`answer_culinary_question`), preserving the active cooking step underneath.
   - `UpdateDataModelMessage` on `/ingredients` toggles checkmarks in-place without recreating the surface.
3. **Touch-to-Voice Sync (`cooking_session_cubit.dart`)**:
   - Subscribe to `_messageProcessor.actions`.
   - **Local actions** (`toggle_ingredient`, `view_ingredients`, `reset_session`) update local Cubit + A2UI data model with zero latency.
   - **Conversational actions** (`select_recipe`, `start_step_by_step`, `next_step`, `previous_step`, `ask_technique`, `return_to_recipe`, `finish_recipe`) forward a prompt via `_liveAiService.sendTextPrompt(prompt)`.

---

## Option A — Short Manual Edit

1. In `lib/a2ui/chef_catalog.dart` (`TODO(workshop-step-3)`), derive the hybrid catalog (note the `CatalogImplementation` return type and `()` component factory calls):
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
2. In `lib/a2ui/chef_message_processor.dart` (`TODO(workshop-step-3)`):
   - Move `CookingStepCard` into A2UI via `renderCookingStep(...)` calling `_upsertSingleComponent(...)` on `mainSurfaceId`.
   - Implement `renderTechniqueSpotlight(...)` (on `spotlightSurfaceId`), `removeSpotlightIfAny()` (`DeleteSurfaceMessage`), and `updateIngredientsDataModel(...)` (`UpdateDataModelMessage` on `/ingredients`):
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
     ```
3. In `lib/services/live_ai_service.dart` (`TODO(workshop-step-3)`), register all 6 pre-defined tools from `chef_live_tools.dart` in `Tool.functionDeclarations([...])`.
4. In `lib/features/cooking_session/bloc/cooking_session_cubit.dart` (`TODO(workshop-step-3)`), dispatch the remaining tools (`show_recipe_ideas`, `show_ingredients`, `answer_culinary_question`, `return_to_recipe`, `finish_recipe`), call `_messageProcessor.renderCookingStep(...)` inside `_showCookingStep()`, and wire `_onUiAction()` + `_promptForUiAction()`.

---

## Option B — AI Agent Prompt

> Read `AGENTS.md`, `lib/a2ui/chef_catalog.dart`, `lib/a2ui/chef_message_processor.dart`, `lib/services/live_ai_service.dart`, and `lib/features/cooking_session/bloc/cooking_session_cubit.dart`.
> Implement Step 3 (Move CookingStepCard into A2UI & Plug In Full Catalog) wherever there is a `TODO(workshop-step-3)` marker:
> 1. In `lib/a2ui/chef_catalog.dart`, return `CatalogImplementation` from `buildChefCatalog()` by deriving `basicCatalog()` with `chefCatalogId` and adding all 5 component factory calls (`recipeIdeaCarouselComponent()`, `ingredientsBoardComponent()`, `cookingStepCardComponent()`, `techniqueSpotlightCardComponent()`, `recipeCompletionCardComponent()`).
> 2. In `lib/a2ui/chef_message_processor.dart`, wire `MessageProcessor<ComponentImplementation>` (`defaultVersion: A2uiProtocolVersion.v1_0`) and implement `renderCookingStep`, `renderTechniqueSpotlight`, `removeSpotlightIfAny`, `updateIngredientsDataModel`, and the remaining surface helpers.
> 3. In `lib/services/live_ai_service.dart`, register all 6 `FunctionDeclaration` tools from `chef_live_tools.dart` and update `_initialGreetingPrompt` to call `show_recipe_ideas` on startup.
> 4. In `lib/features/cooking_session/bloc/cooking_session_cubit.dart`, wire `_messageProcessor.actions`, call `_messageProcessor.renderCookingStep(...)` in `_showCookingStep()`, dispatch all 6 tools, and implement `_onUiAction()` + `_promptForUiAction()`.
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
