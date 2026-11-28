import 'package:chef_gemini/features/cooking_session/widgets/widgets.dart';
import 'package:chef_gemini/models/cooking_state.dart';
import 'package:chef_gemini/services/image_generation_service.dart';
import 'package:chef_gemini/theme/chef_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_helpers.dart';

void main() {
  Widget wrap(Widget child, FakeImageGenerationService imageService) {
    return RepositoryProvider<ImageGenerationService>.value(
      value: imageService,
      child: MaterialApp(
        theme: ChefTheme.dark(),
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    );
  }

  testWidgets('IngredientsBoard toggles items and triggers start cooking', (tester) async {
    final imageService = FakeImageGenerationService();
    addTearDown(imageService.dispose);

    String? toggledId;
    var started = false;

    await tester.pumpWidget(
      wrap(
        IngredientsBoard(
          recipeTitle: 'Bacalhau no Forno',
          summary: 'Gather your ingredients.',
          ingredients: const [
            IngredientItem(
              id: 'cod',
              name: 'Desalted cod',
              amount: '600',
              unit: 'g',
              imageQuery: 'desalted cod',
            ),
          ],
          onToggleIngredient: (item) => toggledId = item.id,
          onStartCooking: () => started = true,
        ),
        imageService,
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Desalted cod'));
    expect(toggledId, 'cod');

    await tester.tap(find.text('Start step-by-step cooking'));
    expect(started, isTrue);
  });

  testWidgets('CookingStepCard displays step details and navigation callbacks', (tester) async {
    final imageService = FakeImageGenerationService();
    addTearDown(imageService.dispose);

    String? askedTechnique;
    var nextTapped = false;

    await tester.pumpWidget(
      wrap(
        CookingStepCard(
          recipeTitle: 'Bacalhau no Forno',
          step: const RecipeStepData(
            stepNumber: 1,
            totalSteps: 3,
            title: 'Caramelize onions',
            instruction: 'Sauté gently in olive oil.',
            imageQuery: 'onions in pan',
            featuredTechnique: 'Sweating onions',
          ),
          onViewIngredients: () {},
          onAskTechnique: (t) => askedTechnique = t,
          onPreviousStep: () {},
          onNextStep: () => nextTapped = true,
          onFinishRecipe: () {},
        ),
        imageService,
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Learn: Sweating onions'));
    expect(askedTechnique, 'Sweating onions');

    await tester.tap(find.text('Next step'));
    expect(nextTapped, isTrue);
  });
}
