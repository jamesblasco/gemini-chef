import 'package:a2ui_core/a2ui_core.dart';
import 'package:a2ui_flutter/a2ui_flutter.dart';
import 'package:json_schema_builder/json_schema_builder.dart';

import '../../features/cooking_session/widgets/widgets.dart';

/// A2UI catalog adapter for `RecipeCompletionCard`.
ComponentImplementation recipeCompletionCardComponent() {
  return ComponentImplementation(
    name: 'RecipeCompletionCard',
    schema: S.object(
      properties: {
        'component': S.string(constValue: 'RecipeCompletionCard'),
        'recipeTitle': CommonSchemasV1.dynamicString,
        'closingMessage': CommonSchemasV1.dynamicString,
        'imageQuery': CommonSchemasV1.dynamicString,
        'checkedCount': CommonSchemasV1.dynamicNumber,
        'totalIngredients': CommonSchemasV1.dynamicNumber,
      },
      required: ['component', 'recipeTitle', 'closingMessage'],
    ),
    builder: (context, node, props, buildChild) {
      final recipeTitle = props.string('recipeTitle') ?? 'Your dish';
      final closingMessage = props.string('closingMessage') ?? 'Your dish is ready. Bom apetite!';
      final imageQuery = props.string('imageQuery') ?? recipeTitle;

      return RecipeCompletionCard(
        recipeTitle: recipeTitle,
        closingMessage: closingMessage,
        imageQuery: imageQuery,
        onResetSession: () => node.context?.dispatchAction({'name': 'reset_session'}),
      );
    },
  );
}
