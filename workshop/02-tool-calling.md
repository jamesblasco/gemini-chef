# Step 2 — First Tool Call: Render a Cooking Step (30–45 min)

**Target checkpoint branch:** `step-2-first-tool`  
**Primary files:**
- `lib/services/chef_live_tools.dart`
- `lib/services/live_ai_service.dart`
- `lib/features/cooking_session/bloc/cooking_session_cubit.dart`

## Goal

Give Chef Gemini its **first structured tool** (`show_recipe_step`), wire the `LiveServerToolCall` → `FunctionResponse` round-trip, and see `CookingStepCard` render **directly on screen** inside `CookingSessionView` the moment Gemini calls it!

---

## Key Concepts

```mermaid
sequenceDiagram
    participant Gemini as Gemini Live API
    participant Live as LiveAiService
    participant Cubit as CookingSessionCubit
    participant UI as CookingSessionView
    Gemini->>Live: LiveServerToolCall (show_recipe_step)
    Live->>Cubit: onToolCalls(calls)
    Cubit->>UI: emit(phase: cookingStep, currentStep: step)
    Cubit->>Live: sendToolResponses([FunctionResponse(name, {'status': 'rendered'}, id)])
    Live->>Gemini: session.sendToolResponse(responses)
    Gemini->>Live: Audio narration of the step
```

1. **One Tool, Immediate Visual Payoff**: `CookingSessionView` already renders `CookingStepCard` directly whenever `state.currentStep != null` (and no A2UI surface exists yet).
2. **Clean Tool Contract**: Every tool execution returns a concise `FunctionResponse` map (e.g. `{'status': 'rendered', 'stepNumber': step.stepNumber, 'totalSteps': step.totalSteps}`) so Gemini knows the card is on screen and narrates the step.

---

## Option A — Short Manual Edit

1. In `lib/services/chef_live_tools.dart` (`TODO(workshop-step-2)`), verify/complete the `showRecipeStep` `FunctionDeclaration`.
2. In `lib/services/live_ai_service.dart` (`TODO(workshop-step-2)`):
   - Pass `tools: [Tool.functionDeclarations([showRecipeStep])]` to `liveGenerativeModel(...)`.
   - In `_handleServerResponse()`, add the `LiveServerToolCall` branch:
     ```dart
     } else if (message is LiveServerToolCall) {
       final calls = message.functionCalls ?? const <FunctionCall>[];
       if (calls.isEmpty) return;
       await onToolCalls?.call(calls);
     }
     ```
   - Implement `sendToolResponses()`:
     ```dart
     final session = _session;
     if (session == null || responses.isEmpty) return;
     await session.sendToolResponse(responses);
     ```
3. In `lib/features/cooking_session/bloc/cooking_session_cubit.dart` (`TODO(workshop-step-2)`), wire `_executeToolCalls()` and handle `'show_recipe_step'` inside `_executeSingleTool()`:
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
   ```dart
   final step = RecipeStepData.fromJson(Map<String, dynamic>.from(args));
   final title = (args['recipeTitle'] as String?)?.trim();
   emit(state.copyWith(
     phase: CookingPhase.cookingStep,
     activeRecipeTitle: (title != null && title.isNotEmpty) ? title : 'Chef Gemini Recipe',
     currentStep: step,
     errorMessage: null,
   ));
   return {'status': 'rendered', 'stepNumber': step.stepNumber, 'totalSteps': step.totalSteps};
   ```

> **Gotcha:** Every `LiveServerToolCall` must return a `FunctionResponse` with the matching `id: call.id` via `session.sendToolResponse(responses)`, or Gemini will wait silently for tool completion.

---

## Option B — AI Agent Prompt

> Read `AGENTS.md`, `lib/services/chef_live_tools.dart`, `lib/services/live_ai_service.dart`, and `lib/features/cooking_session/bloc/cooking_session_cubit.dart`.
> Implement Step 2 (First Tool Call: `show_recipe_step`) wherever there is a `TODO(workshop-step-2)` marker:
> 1. In `lib/services/chef_live_tools.dart`, ensure `showRecipeStep` (`FunctionDeclaration`) is declared with `recipeTitle`, `stepNumber`, `totalSteps`, `title`, `instruction`, `chefTip`, `imageQuery`, and `featuredTechnique`.
> 2. In `lib/services/live_ai_service.dart`, attach `tools: [Tool.functionDeclarations([showRecipeStep])]` to `liveGenerativeModel(...)`, handle `LiveServerToolCall` in `_handleServerResponse()` by calling `await onToolCalls?.call(calls)`, and implement `sendToolResponses()` via `session.sendToolResponse(responses)`.
> 3. In `lib/features/cooking_session/bloc/cooking_session_cubit.dart`, implement `_executeToolCalls()` and handle `'show_recipe_step'` in `_executeSingleTool()` to parse `RecipeStepData`, emit `CookingPhase.cookingStep` + `currentStep`, and return `{'status': 'rendered', 'stepNumber': step.stepNumber, 'totalSteps': step.totalSteps}`.
> Run `flutter analyze && flutter test` when done.

---

## Verify Checklist

- [ ] Start a session and say (or tap the quick-prompt chip) **"Show me step 1"** for Bacalhau no Forno.
- [ ] **`CookingStepCard` appears directly on screen** with the step number, title, instruction, and chef tip while Chef Gemini guides you aloud.
- [ ] Tap **Next step** (or say *"Next step"*) — `show_recipe_step` fires again and updates the card to Step 2.

Stuck? Run `git stash && git checkout step-2-first-tool`.  
Ready to scale from 1 hardcoded card to a full dynamic UI catalog? Continue to [Step 3 — Move into A2UI & Full Catalog](03-a2ui-surfaces.md).
