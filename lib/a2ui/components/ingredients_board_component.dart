import 'package:a2ui_core/a2ui_core.dart';
import 'package:a2ui_flutter/a2ui_flutter.dart';
import 'package:json_schema_builder/json_schema_builder.dart';

import '../../models/cooking_state.dart';
import '../../features/cooking_session/widgets/widgets.dart';

/// A2UI catalog adapter for `IngredientsBoard`.
ComponentImplementation ingredientsBoardComponent() {
  return ComponentImplementation(
    name: 'IngredientsBoard',
    schema: S.object(
      properties: {
        'component': S.string(constValue: 'IngredientsBoard'),
        'recipeTitle': CommonSchemasV1.dynamicString,
        'summary': CommonSchemasV1.dynamicString,
        'items': CommonSchemasV1.dynamicValue,
      },
      required: ['component', 'recipeTitle', 'items'],
    ),
    builder: (context, node, props, buildChild) {
      final recipeTitle = props.string('recipeTitle') ?? 'Selected recipe';
      final summary =
          props.string('summary') ?? 'Gather your ingredients below. Tap each one as you prep it.';
      final rawItems = props.value('items');
      final ingredients = <IngredientItem>[
        if (rawItems is List)
          for (var i = 0; i < rawItems.length; i++)
            if (rawItems[i] is Map)
              IngredientItem.fromJson(Map<String, dynamic>.from(rawItems[i] as Map), index: i),
      ];

      return IngredientsBoard(
        recipeTitle: recipeTitle,
        summary: summary,
        ingredients: ingredients,
        onToggleIngredient: (item) => node.context?.dispatchAction({
          'name': 'toggle_ingredient',
          'context': {'ingredientId': item.id, 'name': item.name},
        }),
        onStartCooking: () => node.context?.dispatchAction({
          'name': 'start_step_by_step',
          'context': {'recipeTitle': recipeTitle},
        }),
      );
    },
  );
}
