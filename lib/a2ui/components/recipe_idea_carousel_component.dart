import 'package:a2ui_core/a2ui_core.dart';
import 'package:a2ui_flutter/a2ui_flutter.dart';
import 'package:json_schema_builder/json_schema_builder.dart';

import '../../models/cooking_state.dart';
import '../../features/cooking_session/widgets/widgets.dart';

/// A2UI catalog adapter for `RecipeIdeaCarousel`.
ComponentImplementation recipeIdeaCarouselComponent() {
  return ComponentImplementation(
    name: 'RecipeIdeaCarousel',
    schema: S.object(
      properties: {
        'component': S.string(constValue: 'RecipeIdeaCarousel'),
        'greetingPrompt': CommonSchemasV1.dynamicString,
        'items': CommonSchemasV1.dynamicValue,
      },
      required: ['component', 'items'],
    ),
    builder: (context, node, props, buildChild) {
      final prompt = props.string('greetingPrompt') ?? 'What would you like to cook today?';
      final rawItems = props.value('items');
      final ideas = <RecipeIdea>[
        if (rawItems is List)
          for (var i = 0; i < rawItems.length; i++)
            if (rawItems[i] is Map)
              RecipeIdea.fromJson(Map<String, dynamic>.from(rawItems[i] as Map), index: i),
      ];

      return RecipeIdeaCarousel(
        greetingPrompt: prompt,
        ideas: ideas,
        onSelectRecipe: (idea) => node.context?.dispatchAction({
          'name': 'select_recipe',
          'context': {'recipeId': idea.id, 'title': idea.title},
        }),
      );
    },
  );
}
