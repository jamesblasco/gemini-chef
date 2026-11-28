import 'package:flutter/material.dart';

import '../../../models/cooking_state.dart';
import '../../../theme/chef_theme.dart';
import '../../../widgets/common/common.dart';

/// Stacked mid-recipe Chef Spotlight card answering a culinary question
/// without losing the active recipe step underneath.
class TechniqueSpotlightCard extends StatelessWidget {
  const TechniqueSpotlightCard({
    super.key,
    required this.spotlight,
    required this.pausedStepNumber,
    required this.pausedStepTitle,
    required this.onReturnToRecipe,
  });

  final TechniqueSpotlightData? spotlight;
  final int pausedStepNumber;
  final String pausedStepTitle;
  final VoidCallback onReturnToRecipe;

  @override
  Widget build(BuildContext context) {
    final data = spotlight;
    if (data == null) return const SizedBox.shrink();

    final colors = context.colors;
    final textTheme = context.textTheme;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 680),
      child: Card(
        color: colors.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: colors.primary, width: 1.2),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Row(
                    children: [
                      Text('CHEF SPOTLIGHT', style: textTheme.labelSmall),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: onReturnToRecipe,
                        icon: const Icon(Icons.arrow_back_rounded, size: 18),
                        label: Text('Back to Step $pausedStepNumber'),
                      ),
                    ],
                  ),
                  Text(data.techniqueName, style: textTheme.headlineSmall),
                  if (pausedStepTitle.isNotEmpty)
                    Text(
                      'Paused: Step $pausedStepNumber — $pausedStepTitle',
                      style: textTheme.bodySmall,
                    ),
                ],
              ),
              ChefImage(
                query: data.imageQuery,
                category: 'technique',
                height: 190,
                width: double.infinity,
              ),
              if (data.summary.isNotEmpty) Text(data.summary, style: textTheme.bodyLarge),
              if (data.whyBetterForRecipe.isNotEmpty)
                Text(
                  'Why it matters: ${data.whyBetterForRecipe}',
                  style: textTheme.bodyMedium?.copyWith(color: colors.onPrimaryContainer),
                ),
              if (data.comparisonWithAlternatives.isNotEmpty)
                Text(
                  'Comparison: ${data.comparisonWithAlternatives}',
                  style: textTheme.bodyMedium,
                ),
              if (data.steps.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6,
                  children: [
                    for (var i = 0; i < data.steps.length; i++)
                      Text(
                        '${i + 1}. ${data.steps[i]}',
                        style: textTheme.bodyMedium?.copyWith(color: colors.onSurface),
                      ),
                  ],
                ),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onReturnToRecipe,
                  icon: const Icon(Icons.restaurant_menu_rounded),
                  label: Text('Return to Step $pausedStepNumber'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
