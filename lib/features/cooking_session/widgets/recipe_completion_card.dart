import 'package:flutter/material.dart';

import '../../../theme/chef_theme.dart';
import '../../../widgets/common/common.dart';

/// Celebratory completion card rendered when `finish_recipe` is called.
class RecipeCompletionCard extends StatelessWidget {
  const RecipeCompletionCard({
    super.key,
    required this.recipeTitle,
    required this.closingMessage,
    required this.imageQuery,
    required this.onResetSession,
  });

  final String recipeTitle;
  final String closingMessage;
  final String imageQuery;
  final VoidCallback onResetSession;

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: context.colors.primary.withValues(alpha: 0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          spacing: 18,
          children: [
            Text('BOM APETITE!', style: textTheme.labelSmall),
            Text(recipeTitle, textAlign: TextAlign.center, style: textTheme.headlineMedium),
            ChefImage(query: imageQuery, category: 'recipe', height: 240, width: double.infinity),
            Text(closingMessage, textAlign: TextAlign.center, style: textTheme.bodyLarge),
            FilledButton.icon(
              onPressed: onResetSession,
              icon: const Icon(Icons.replay_rounded),
              label: const Text('Cook another dish'),
            ),
          ],
        ),
      ),
    );
  }
}
