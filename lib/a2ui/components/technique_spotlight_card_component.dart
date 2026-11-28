import 'package:a2ui_core/a2ui_core.dart';
import 'package:a2ui_flutter/a2ui_flutter.dart';
import 'package:json_schema_builder/json_schema_builder.dart';

import '../../models/cooking_state.dart';
import '../../features/cooking_session/widgets/widgets.dart';

/// A2UI catalog adapter for `TechniqueSpotlightCard`.
ComponentImplementation techniqueSpotlightCardComponent() {
  return ComponentImplementation(
    name: 'TechniqueSpotlightCard',
    schema: S.object(
      properties: {
        'component': S.string(constValue: 'TechniqueSpotlightCard'),
        'spotlight': CommonSchemasV1.dynamicValue,
        'pausedStepNumber': CommonSchemasV1.dynamicNumber,
        'pausedStepTitle': CommonSchemasV1.dynamicString,
      },
      required: ['component', 'spotlight'],
    ),
    builder: (context, node, props, buildChild) {
      final rawSpotlight = props.value('spotlight');
      final spotlight = rawSpotlight is Map
          ? TechniqueSpotlightData.fromJson(Map<String, dynamic>.from(rawSpotlight))
          : null;
      final pausedStepNumber = props.number('pausedStepNumber')?.toInt() ?? 1;
      final pausedStepTitle = props.string('pausedStepTitle') ?? '';

      return TechniqueSpotlightCard(
        spotlight: spotlight,
        pausedStepNumber: pausedStepNumber,
        pausedStepTitle: pausedStepTitle,
        onReturnToRecipe: () => node.context?.dispatchAction({
          'name': 'return_to_recipe',
          'context': {'stepNumber': pausedStepNumber},
        }),
      );
    },
  );
}
