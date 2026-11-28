import 'dart:async';
import 'dart:developer' as dev;

import 'package:a2ui_core/a2ui_core.dart';
import 'package:a2ui_flutter/a2ui_flutter.dart';
import 'package:flutter/foundation.dart';

import '../models/cooking_state.dart';
import 'chef_catalog.dart';

/// Owns the A2UI v1.0 `MessageProcessor` and dual surfaces
/// (`main_recipe_surface` and stacked `spotlight_surface`), forwarding user
/// renderer actions as a broadcast [actions] stream to `CookingSessionCubit`.
class ChefMessageProcessor {
  static const String mainSurfaceId = 'main_recipe_surface';
  static const String spotlightSurfaceId = 'spotlight_surface';
  static const String _wireVersion = '1.0';

  ChefMessageProcessor() {
    _processor = MessageProcessor<ComponentImplementation>(
      catalogs: [buildChefCatalog()],
      defaultVersion: A2uiProtocolVersion.v1_0,
      validationConfig: const ValidationConfig(allowOrphanComponents: true),
      onAction: _onProcessorAction,
      onError: (err) {
        dev.log('A2UI surface error: ${err.code} ${err.message}');
      },
    );
  }

  late final MessageProcessor<ComponentImplementation> _processor;
  final StreamController<A2uiRendererAction> _actionController =
      StreamController<A2uiRendererAction>.broadcast();
  final ValueNotifier<int> _surfaceVersion = ValueNotifier<int>(0);
  bool _disposed = false;

  /// Stream of A2UI renderer actions triggered by user taps on surfaces.
  Stream<A2uiRendererAction> get actions => _actionController.stream;

  /// Increments whenever a surface is created or deleted so UI widgets re-bind.
  ValueListenable<int> get surfaceVersion => _surfaceVersion;

  SurfaceModel<ComponentImplementation>? get mainSurface =>
      _processor.model.getSurface(mainSurfaceId);

  SurfaceModel<ComponentImplementation>? get spotlightSurface =>
      _processor.model.getSurface(spotlightSurfaceId);

  void _bumpSurfaceVersion() {
    if (!_disposed) _surfaceVersion.value++;
  }

  void renderRecipeIdeas(List<RecipeIdea> ideas, {required String greetingPrompt}) {
    removeSpotlightIfAny();
    _upsertSingleComponent(
      surfaceId: mainSurfaceId,
      component: const {
        'id': 'ideas_carousel',
        'component': 'RecipeIdeaCarousel',
        'greetingPrompt': {'@path': '/greetingPrompt'},
        'items': {'@path': '/ideas'},
      },
      dataModel: {'greetingPrompt': greetingPrompt, 'ideas': ideas.map((e) => e.toJson()).toList()},
    );
  }

  void renderIngredientsBoard({
    required String recipeTitle,
    required String summary,
    required List<IngredientItem> ingredients,
  }) {
    removeSpotlightIfAny();
    _upsertSingleComponent(
      surfaceId: mainSurfaceId,
      component: const {
        'id': 'ingredients_board',
        'component': 'IngredientsBoard',
        'recipeTitle': {'@path': '/recipeTitle'},
        'summary': {'@path': '/summary'},
        'items': {'@path': '/ingredients'},
      },
      dataModel: {
        'recipeTitle': recipeTitle,
        'summary': summary,
        'ingredients': ingredients.map((e) => e.toJson()).toList(),
      },
    );
  }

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

  void renderRecipeCompleted({
    required String recipeTitle,
    required String closingMessage,
    required String imageQuery,
    required int checkedCount,
    required int totalIngredients,
  }) {
    removeSpotlightIfAny();
    _upsertSingleComponent(
      surfaceId: mainSurfaceId,
      component: const {
        'id': 'recipe_completion_card',
        'component': 'RecipeCompletionCard',
        'recipeTitle': {'@path': '/recipeTitle'},
        'closingMessage': {'@path': '/closingMessage'},
        'imageQuery': {'@path': '/imageQuery'},
        'checkedCount': {'@path': '/checkedCount'},
        'totalIngredients': {'@path': '/totalIngredients'},
      },
      dataModel: {
        'recipeTitle': recipeTitle,
        'closingMessage': closingMessage,
        'imageQuery': imageQuery,
        'checkedCount': checkedCount,
        'totalIngredients': totalIngredients,
      },
    );
  }

  void clearAllSurfaces() {
    removeSpotlightIfAny();
    if (mainSurface == null) return;
    _processor.processMessages(
      DeleteSurfaceMessage(version: _wireVersion, surfaceId: mainSurfaceId),
    );
    _bumpSurfaceVersion();
  }

  void _upsertSingleComponent({
    required String surfaceId,
    required Map<String, Object?> component,
    required Map<String, Object?> dataModel,
  }) {
    final components = [
      {
        'id': 'root',
        'component': 'List',
        'direction': 'vertical',
        'children': [component['id']],
      },
      component,
    ];
    final surfaceExists = _processor.model.getSurface(surfaceId) != null;

    _processor.processMessages(
      surfaceExists
          ? [
              UpdateComponentsMessage(
                version: _wireVersion,
                surfaceId: surfaceId,
                components: components,
              ),
              UpdateDataModelMessage(version: _wireVersion, surfaceId: surfaceId, value: dataModel),
            ]
          : CreateSurfaceMessage(
              version: _wireVersion,
              surfaceId: surfaceId,
              catalogId: chefCatalogId,
              components: components,
              dataModel: dataModel,
            ),
    );
    _bumpSurfaceVersion();
  }

  void _onProcessorAction(A2uiRendererAction action) {
    if (_disposed || _actionController.isClosed) return;
    _actionController.add(action);
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _processor.dispose();
    _surfaceVersion.dispose();
    unawaited(_actionController.close());
  }
}
