import 'package:chef_gemini/a2ui/a2ui.dart';
import 'package:chef_gemini/models/cooking_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ChefMessageProcessor', () {
    late ChefMessageProcessor processor;

    setUp(() {
      processor = ChefMessageProcessor();
    });

    tearDown(() {
      processor.dispose();
    });

    test('renders main surface and stacks spotlight without losing main', () {
      processor.renderCookingStep(
        recipeTitle: 'Bacalhau no Forno',
        step: const RecipeStepData(
          stepNumber: 2,
          totalSteps: 5,
          title: 'Roast cod',
          instruction: 'Bake at 190°C for 25 minutes.',
          imageQuery: 'bacalhau roasting dish',
        ),
      );
      expect(processor.mainSurface, isNotNull);
      expect(processor.spotlightSurface, isNull);

      processor.renderTechniqueSpotlight(
        spotlight: const TechniqueSpotlightData(
          techniqueName: 'Desalting Cod',
          summary: 'Soak in cold water for 24–48 hours.',
          imageQuery: 'salted cod soaking',
        ),
        pausedStepNumber: 2,
        pausedStepTitle: 'Roast cod',
      );
      expect(processor.mainSurface, isNotNull);
      expect(processor.spotlightSurface, isNotNull);

      processor.removeSpotlightIfAny();
      expect(processor.mainSurface, isNotNull);
      expect(processor.spotlightSurface, isNull);
    });

    test('clearAllSurfaces deletes both surfaces', () {
      processor.renderRecipeIdeas(const [
        RecipeIdea(id: '1', title: 'Bacalhau no Forno', imageQuery: 'bacalhau no forno'),
      ], greetingPrompt: 'Olá! What shall we cook?');
      expect(processor.mainSurface, isNotNull);

      processor.clearAllSurfaces();
      expect(processor.mainSurface, isNull);
      expect(processor.spotlightSurface, isNull);
    });
  });
}
