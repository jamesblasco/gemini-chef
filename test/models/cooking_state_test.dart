import 'dart:typed_data';

import 'package:chef_gemini/models/cooking_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Cooking models', () {
    test('RecipeIdea.fromJson uses safe defaults and round-trips toJson', () {
      final idea = RecipeIdea.fromJson({'title': 'Bacalhau no Forno'});
      expect(idea.id, 'recipe_0');
      expect(idea.title, 'Bacalhau no Forno');
      expect(idea.imageQuery, 'Bacalhau no Forno');
      expect(idea.toJson()['title'], 'Bacalhau no Forno');
    });

    test('IngredientItem.quantityLabel combines amount and unit', () {
      const item = IngredientItem(
        id: 'cod',
        name: 'Salted cod',
        amount: '600',
        unit: 'g',
        imageQuery: 'salted cod fillet',
      );
      expect(item.quantityLabel, '600 g');
      expect(item.copyWith(isChecked: true).isChecked, isTrue);
    });

    test('RecipeStepData clamps stepNumber and defaults imageQuery to title', () {
      final step = RecipeStepData.fromJson({
        'stepNumber': 2,
        'totalSteps': 5,
        'title': 'Caramelize onions',
        'instruction': 'Cook slowly in olive oil.',
      });
      expect(step.stepNumber, 2);
      expect(step.imageQuery, 'Caramelize onions');
      expect(step.toJson()['title'], 'Caramelize onions');
    });

    test('TechniqueSpotlightData parses topicTitle and steps', () {
      final spotlight = TechniqueSpotlightData.fromJson({
        'topicTitle': 'Julienne Cut',
        'summary': 'Thin uniform matchsticks.',
        'whyItMattersForRecipe': 'Cooks evenly.',
        'steps': ['Square off', 'Slice thin', 'Cut matchsticks'],
      });
      expect(spotlight.techniqueName, 'Julienne Cut');
      expect(spotlight.whyBetterForRecipe, 'Cooks evenly.');
      expect(spotlight.steps, hasLength(3));
    });

    test('ResolvedImage.hasVisual reflects non-empty bytes', () {
      expect(const ResolvedImage.loading('cod').hasVisual, isFalse);
      expect(const ResolvedImage.unavailable('cod').hasVisual, isFalse);
      final ok = ResolvedImage(
        query: 'cod',
        source: ResolvedImageSource.aiGenerated,
        bytes: Uint8List.fromList([1, 2, 3]),
      );
      expect(ok.hasVisual, isTrue);
    });
  });
}
