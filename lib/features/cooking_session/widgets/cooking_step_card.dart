import 'package:flutter/material.dart';

import '../../../models/cooking_state.dart';
import '../../../theme/chef_theme.dart';
import '../../../widgets/common/common.dart';

/// Guided step-by-step cooking card with chef tip and touch-to-voice controls.
class CookingStepCard extends StatelessWidget {
  const CookingStepCard({
    super.key,
    required this.recipeTitle,
    required this.step,
    required this.onViewIngredients,
    required this.onAskTechnique,
    required this.onPreviousStep,
    required this.onNextStep,
    required this.onFinishRecipe,
  });

  final String recipeTitle;
  final RecipeStepData? step;
  final VoidCallback onViewIngredients;
  final void Function(String technique) onAskTechnique;
  final VoidCallback onPreviousStep;
  final VoidCallback onNextStep;
  final VoidCallback onFinishRecipe;

  @override
  Widget build(BuildContext context) {
    final activeStep = step;
    if (activeStep == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final colors = context.colors;
    final textTheme = context.textTheme;
    final isLastStep = activeStep.stepNumber >= activeStep.totalSteps;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 14,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Row(
                  children: [
                    Text(
                      'STEP ${activeStep.stepNumber} OF ${activeStep.totalSteps}',
                      style: textTheme.labelSmall,
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: onViewIngredients,
                      icon: const Icon(Icons.checklist_rounded, size: 18),
                      label: const Text('Ingredients'),
                    ),
                  ],
                ),
                Text(recipeTitle, style: textTheme.bodySmall),
                Text(activeStep.title, style: textTheme.headlineSmall),
              ],
            ),
            ChefImage(
              query: activeStep.imageQuery,
              category: 'food',
              height: 220,
              width: double.infinity,
            ),
            Text(activeStep.instruction, style: textTheme.bodyLarge),
            if (activeStep.chefTip.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Chef tip: ${activeStep.chefTip}',
                  style: textTheme.bodyMedium?.copyWith(color: colors.onPrimaryContainer),
                ),
              ),
            if (activeStep.featuredTechnique != null &&
                activeStep.featuredTechnique!.trim().isNotEmpty)
              OutlinedButton.icon(
                onPressed: () => onAskTechnique(activeStep.featuredTechnique!.trim()),
                icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                label: Text('Learn: ${activeStep.featuredTechnique}'),
              ),
            Row(
              children: [
                if (activeStep.stepNumber > 1)
                  OutlinedButton.icon(
                    onPressed: onPreviousStep,
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('Previous'),
                  ),
                const Spacer(),
                FilledButton.icon(
                  onPressed: isLastStep ? onFinishRecipe : onNextStep,
                  icon: Icon(isLastStep ? Icons.celebration_rounded : Icons.arrow_forward_rounded),
                  label: Text(isLastStep ? 'Finish recipe' : 'Next step'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
