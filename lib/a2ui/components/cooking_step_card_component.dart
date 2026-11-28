import 'package:a2ui_core/a2ui_core.dart';
import 'package:a2ui_flutter/a2ui_flutter.dart';
import 'package:json_schema_builder/json_schema_builder.dart';

import '../../models/cooking_state.dart';
import '../../features/cooking_session/widgets/widgets.dart';

/// A2UI catalog adapter for `CookingStepCard`.
ComponentImplementation cookingStepCardComponent() {
  return ComponentImplementation(
    name: 'CookingStepCard',
    schema: S.object(
      properties: {
        'component': S.string(constValue: 'CookingStepCard'),
        'recipeTitle': CommonSchemasV1.dynamicString,
        'step': CommonSchemasV1.dynamicValue,
      },
      required: ['component', 'recipeTitle', 'step'],
    ),
    builder: (context, node, props, buildChild) {
      final recipeTitle = props.string('recipeTitle') ?? 'Cooking';
      final rawStep = props.value('step');
      final step = rawStep is Map
          ? RecipeStepData.fromJson(Map<String, dynamic>.from(rawStep))
          : null;

      return CookingStepCard(
        recipeTitle: recipeTitle,
        step: step,
        onViewIngredients: () => node.context?.dispatchAction({'name': 'view_ingredients'}),
        onAskTechnique: (technique) => node.context?.dispatchAction({
          'name': 'ask_technique',
          'context': {'technique': technique},
        }),
        onPreviousStep: () => node.context?.dispatchAction({
          'name': 'previous_step',
          'context': {'currentStep': step?.stepNumber ?? 1},
        }),
        onNextStep: () => node.context?.dispatchAction({
          'name': 'next_step',
          'context': {'currentStep': step?.stepNumber ?? 1},
        }),
        onFinishRecipe: () => node.context?.dispatchAction({
          'name': 'finish_recipe',
          'context': {'currentStep': step?.stepNumber ?? 1},
        }),
      );
    },
  );
}
