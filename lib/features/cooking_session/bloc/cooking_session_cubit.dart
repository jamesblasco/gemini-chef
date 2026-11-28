import 'dart:async';
import 'dart:developer' as dev;

import 'package:a2ui_core/a2ui_core.dart' show A2uiRendererAction;
import 'package:firebase_ai/firebase_ai.dart' show FunctionCall, FunctionResponse;
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../a2ui/chef_message_processor.dart';
import '../../../models/cooking_state.dart';
import '../../../services/services.dart';

/// Single Cubit owning [CookingSessionState], Gemini Live tool call
/// orchestration, A2UI surface synchronization, and touch-to-voice routing.
class CookingSessionCubit extends Cubit<CookingSessionState> {
  CookingSessionCubit({
    required this._liveAiService,
    required this._imageService,
    required this._messageProcessor,
  }) : super(const CookingSessionState()) {
    _liveAiService
      ..onConnecting = _onConnecting
      ..onConnected = _onConnected
      ..onToolCalls = _executeToolCalls
      ..onError = _onError
      ..onDisconnected = _onDisconnected;
    _uiActionSub = _messageProcessor.actions.listen(_onUiAction);
  }

  final LiveAiService _liveAiService;
  final ImageGenerationService _imageService;
  final ChefMessageProcessor _messageProcessor;

  late final StreamSubscription<A2uiRendererAction> _uiActionSub;

  ChefMessageProcessor get messageProcessor => _messageProcessor;
  ValueListenable<bool> get isModelSpeaking => _liveAiService.isModelSpeaking;

  Future<void> startSession() => _liveAiService.startSession();

  Future<void> stopSession({bool resetToIdle = true}) async {
    if (resetToIdle) {
      _messageProcessor.clearAllSurfaces();
      _liveAiService.setMicMuted(false);
      emit(const CookingSessionState(phase: CookingPhase.idle));
    }
    await _liveAiService.stopSession();
  }

  void toggleMicMute() {
    final nextMuted = !state.isMicMuted;
    _liveAiService.setMicMuted(nextMuted);
    emit(state.copyWith(isMicMuted: nextMuted));
  }

  Future<void> sendTextPrompt(String prompt) async {
    final trimmed = prompt.trim();
    if (trimmed.isEmpty) return;
    await _liveAiService.sendTextPrompt(trimmed);
  }

  Future<void> toggleCamera() async {
    if (state.isCameraActive) {
      await _liveAiService.setCameraEnabled(false);
      emit(state.copyWith(isCameraActive: false, errorMessage: null));
      return;
    }

    final errorMessage = await _liveAiService.setCameraEnabled(true);
    emit(state.copyWith(isCameraActive: errorMessage == null, errorMessage: errorMessage));
  }

  void dismissSpotlight() => _dismissTechniqueSpotlight();

  // ---------------------------------------------------------------------------
  // LiveAiService lifecycle callbacks
  // ---------------------------------------------------------------------------

  void _onConnecting() {
    if (isClosed) return;
    emit(state.copyWith(phase: CookingPhase.connecting, errorMessage: null));
  }

  void _onConnected() {
    if (isClosed) return;
    emit(state.copyWith(phase: CookingPhase.discovering, errorMessage: null));
  }

  void _onError({required String message, required bool returnToIdle}) {
    if (isClosed) return;
    if (!returnToIdle &&
        (state.phase == CookingPhase.completed || state.phase == CookingPhase.idle)) {
      return;
    }
    emit(
      state.copyWith(
        phase: returnToIdle ? CookingPhase.idle : state.phase,
        errorMessage: message,
        isCameraActive: returnToIdle ? false : state.isCameraActive,
      ),
    );
  }

  void _onDisconnected(String errorMessage) {
    if (isClosed) return;
    if (state.phase == CookingPhase.completed || state.phase == CookingPhase.idle) return;
    final fallbackPhase = _messageProcessor.mainSurface == null
        ? CookingPhase.idle
        : state.phase;
    emit(state.copyWith(phase: fallbackPhase, isCameraActive: false, errorMessage: errorMessage));
  }

  // ---------------------------------------------------------------------------
  // Gemini Live tool execution
  // ---------------------------------------------------------------------------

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

  Map<String, Object?> _executeSingleTool(String name, Map<String, Object?> args) {
    dev.log('CookingSessionCubit executing tool: $name');
    return switch (name) {
      'show_recipe_ideas' => _showRecipeIdeas(args),
      'show_ingredients' => _showIngredients(args),
      'show_recipe_step' => _showCookingStep(args),
      'answer_culinary_question' => _showTechniqueSpotlight(args),
      'return_to_recipe' => _returnToRecipe(),
      'finish_recipe' => _finishRecipe(args),
      _ => {'error': 'Unknown tool $name'},
    };
  }

  Map<String, Object?> _showRecipeIdeas(Map<String, Object?> args) {
    final greeting = (args['greetingPrompt'] as String?) ?? 'What would you like to cook today?';
    final ideas = _parseList(args['ideas'], (json, i) => RecipeIdea.fromJson(json, index: i));

    for (final idea in ideas) {
      _imageService.preloadImage(idea.imageQuery, category: 'recipe');
    }
    _messageProcessor.renderRecipeIdeas(ideas, greetingPrompt: greeting);
    emit(state.copyWith(phase: CookingPhase.discovering, errorMessage: null));

    return {'status': 'rendered', 'ideaCount': ideas.length};
  }

  Map<String, Object?> _showIngredients(Map<String, Object?> args) {
    final recipeTitle = (args['recipeTitle'] as String?) ?? 'Selected recipe';
    final ingredients = _parseList(
      args['ingredients'],
      (json, i) => IngredientItem.fromJson(json, index: i),
    );

    _renderIngredientsBoard(
      recipeTitle: recipeTitle,
      ingredients: ingredients,
      summary: args['summary'] as String?,
    );

    return {
      'status': 'rendered',
      'recipeTitle': recipeTitle,
      'ingredientCount': ingredients.length,
    };
  }

  Map<String, Object?> _showCookingStep(Map<String, Object?> args) {
    final step = RecipeStepData.fromJson(Map<String, dynamic>.from(args));
    final rawTitle = args['recipeTitle'] as String?;
    final title = (rawTitle != null && rawTitle.trim().isNotEmpty)
        ? rawTitle.trim()
        : (state.activeRecipeTitle.isNotEmpty ? state.activeRecipeTitle : 'Chef Gemini Recipe');

    _imageService.preloadImage(step.imageQuery, category: 'food');
    _messageProcessor.renderCookingStep(recipeTitle: title, step: step);
    emit(
      state.copyWith(
        phase: CookingPhase.cookingStep,
        activeRecipeTitle: title,
        currentStep: step,
        errorMessage: null,
      ),
    );

    return {'status': 'rendered', 'stepNumber': step.stepNumber, 'totalSteps': step.totalSteps};
  }

  Map<String, Object?> _showTechniqueSpotlight(Map<String, Object?> args) {
    final spotlight = TechniqueSpotlightData.fromJson(Map<String, dynamic>.from(args));
    _imageService.preloadImage(spotlight.imageQuery, category: 'technique');

    final priorPhase = state.phase == CookingPhase.techniqueSpotlight
        ? (state.phaseBeforeSpotlight ?? CookingPhase.cookingStep)
        : state.phase;
    _messageProcessor.renderTechniqueSpotlight(
      spotlight: spotlight,
      pausedStepNumber: state.currentStep?.stepNumber ?? 1,
      pausedStepTitle: state.currentStep?.title ?? '',
    );
    emit(
      state.copyWith(
        phase: CookingPhase.techniqueSpotlight,
        phaseBeforeSpotlight: priorPhase,
      ),
    );

    return {
      'status': 'spotlight_opened',
      'topicTitle': spotlight.techniqueName,
      'pausedStepNumber': state.currentStep?.stepNumber ?? 1,
    };
  }

  Map<String, Object?> _returnToRecipe() {
    _dismissTechniqueSpotlight();
    return {
      'status': 'returned_to_recipe',
      'phase': state.phase.name,
      'stepNumber': state.currentStep?.stepNumber ?? 1,
    };
  }

  Map<String, Object?> _finishRecipe(Map<String, Object?> args) {
    final recipeTitle = (args['recipeTitle'] as String?) ?? state.activeRecipeTitle;
    final closingMessage =
        (args['closingMessage'] as String?) ?? 'Amazing job! Your dish is ready. Bom apetite!';
    final rawQuery = args['imageQuery'] as String?;
    final resolvedQuery = (rawQuery != null && rawQuery.trim().isNotEmpty)
        ? rawQuery.trim()
        : recipeTitle;

    _imageService.preloadImage(resolvedQuery, category: 'recipe');
    _messageProcessor.renderRecipeCompleted(
      recipeTitle: recipeTitle,
      closingMessage: closingMessage,
      imageQuery: resolvedQuery,
      checkedCount: state.checkedIngredientCount,
      totalIngredients: state.ingredients.length,
    );
    emit(state.copyWith(phase: CookingPhase.completed, activeRecipeTitle: recipeTitle));

    return {'status': 'completed'};
  }

  // ---------------------------------------------------------------------------
  // Shared UI helpers & touch-to-voice routing
  // ---------------------------------------------------------------------------

  void _renderIngredientsBoard({
    required String recipeTitle,
    required List<IngredientItem> ingredients,
    String? summary,
  }) {
    for (final item in ingredients) {
      _imageService.preloadImage(item.imageQuery, category: 'ingredient');
    }
    _messageProcessor.renderIngredientsBoard(
      recipeTitle: recipeTitle,
      summary: summary ?? 'Gather your ingredients below. Tap each one as you prep it.',
      ingredients: ingredients,
    );
    emit(
      state.copyWith(
        phase: CookingPhase.ingredientsPrep,
        activeRecipeTitle: recipeTitle,
        ingredients: ingredients,
        errorMessage: null,
      ),
    );
  }

  void _dismissTechniqueSpotlight() {
    _messageProcessor.removeSpotlightIfAny();
    final restoredPhase =
        state.phaseBeforeSpotlight ??
        (state.currentStep != null
            ? CookingPhase.cookingStep
            : (state.ingredients.isNotEmpty
                  ? CookingPhase.ingredientsPrep
                  : CookingPhase.discovering));

    emit(state.copyWith(phase: restoredPhase, phaseBeforeSpotlight: null));
  }

  Future<void> _onUiAction(A2uiRendererAction action) async {
    switch (action.name) {
      case 'toggle_ingredient':
        final id = action.context['ingredientId'] as String?;
        if (id != null && id.isNotEmpty) _toggleIngredientChecked(id);
        return;
      case 'view_ingredients':
        if (state.ingredients.isNotEmpty) {
          _renderIngredientsBoard(
            recipeTitle: state.activeRecipeTitle,
            ingredients: state.ingredients,
          );
        }
        return;
      case 'reset_session':
        await stopSession(resetToIdle: true);
        return;
      case 'return_to_recipe':
        _dismissTechniqueSpotlight();
    }

    final prompt = _promptForUiAction(action);
    if (prompt != null) {
      await _liveAiService.sendTextPrompt(prompt);
    }
  }

  void _toggleIngredientChecked(String ingredientId) {
    final updated = [
      for (final item in state.ingredients)
        if (item.id == ingredientId) item.copyWith(isChecked: !item.isChecked) else item,
    ];
    emit(state.copyWith(ingredients: updated));
    if (state.phase == CookingPhase.ingredientsPrep) {
      _messageProcessor.updateIngredientsDataModel(updated);
    }
  }

  static String? _promptForUiAction(A2uiRendererAction action) {
    return switch (action.name) {
      'select_recipe' =>
        'The user tapped "${action.context['title']}". Call `show_ingredients` and welcome them to prep.',
      'start_step_by_step' =>
        'The user tapped Start cooking for "${action.context['recipeTitle']}". Call `show_recipe_step` for Step 1.',
      'next_step' =>
        'The user finished Step ${action.context['currentStep']} and tapped Next step. Call `show_recipe_step` for the next step.',
      'previous_step' =>
        'The user tapped Previous from Step ${action.context['currentStep']}. Call `show_recipe_step` for the previous step.',
      'ask_technique' =>
        'The user tapped to ask about "${action.context['technique']}". Call `answer_culinary_question` and explain it.',
      'return_to_recipe' =>
        'The user tapped Back to step ${action.context['stepNumber']}. The spotlight is already closed (do NOT call `return_to_recipe` again). Continue guiding Step ${action.context['stepNumber']}.',
      'finish_recipe' =>
        'The user tapped Finish recipe! Call `finish_recipe` and congratulate them ("Bom apetite!").',
      _ => null,
    };
  }

  static List<T> _parseList<T>(
    Object? raw,
    T Function(Map<String, dynamic> json, int index) fromJson,
  ) {
    if (raw is! List) return const [];
    return [
      for (var i = 0; i < raw.length; i++)
        if (raw[i] is Map) fromJson(Map<String, dynamic>.from(raw[i] as Map), i),
    ];
  }

  @override
  Future<void> close() async {
    _liveAiService
      ..onConnecting = null
      ..onConnected = null
      ..onToolCalls = null
      ..onError = null
      ..onDisconnected = null;
    await _uiActionSub.cancel();
    return super.close();
  }
}
