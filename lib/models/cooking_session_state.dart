import 'cooking_phase.dart';
import 'ingredient_item.dart';
import 'recipe_step_data.dart';

const _unset = Object();

/// Complete reactive state of a Chef Gemini cooking session.
class CookingSessionState {
  const CookingSessionState({
    this.phase = CookingPhase.idle,
    this.activeRecipeTitle = '',
    this.ingredients = const <IngredientItem>[],
    this.currentStep,
    this.phaseBeforeSpotlight,
    this.isMicMuted = false,
    this.isCameraActive = false,
    this.errorMessage,
  });

  final CookingPhase phase;
  final String activeRecipeTitle;
  final List<IngredientItem> ingredients;
  final RecipeStepData? currentStep;
  final CookingPhase? phaseBeforeSpotlight;
  final bool isMicMuted;
  final bool isCameraActive;
  final String? errorMessage;

  bool get isSessionActive => phase != CookingPhase.idle;

  int get checkedIngredientCount => ingredients.where((item) => item.isChecked).length;

  CookingSessionState copyWith({
    CookingPhase? phase,
    String? activeRecipeTitle,
    List<IngredientItem>? ingredients,
    Object? currentStep = _unset,
    Object? phaseBeforeSpotlight = _unset,
    bool? isMicMuted,
    bool? isCameraActive,
    Object? errorMessage = _unset,
  }) => CookingSessionState(
    phase: phase ?? this.phase,
    activeRecipeTitle: activeRecipeTitle ?? this.activeRecipeTitle,
    ingredients: ingredients ?? this.ingredients,
    currentStep: identical(currentStep, _unset) ? this.currentStep : currentStep as RecipeStepData?,
    phaseBeforeSpotlight: identical(phaseBeforeSpotlight, _unset)
        ? this.phaseBeforeSpotlight
        : phaseBeforeSpotlight as CookingPhase?,
    isMicMuted: isMicMuted ?? this.isMicMuted,
    isCameraActive: isCameraActive ?? this.isCameraActive,
    errorMessage: identical(errorMessage, _unset) ? this.errorMessage : errorMessage as String?,
  );
}
