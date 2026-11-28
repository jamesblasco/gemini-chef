import 'package:flutter/material.dart';

import '../../../models/cooking_state.dart';
import '../../../theme/chef_theme.dart';
import '../../../widgets/common/common.dart';

/// Displays interactive recipe suggestion cards during discovery.
class RecipeIdeaCarousel extends StatelessWidget {
  const RecipeIdeaCarousel({
    super.key,
    required this.greetingPrompt,
    required this.ideas,
    required this.onSelectRecipe,
  });

  final String greetingPrompt;
  final List<RecipeIdea> ideas;
  final void Function(RecipeIdea idea) onSelectRecipe;

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('CHEF GEMINI SUGGESTS', style: textTheme.labelSmall),
        const SizedBox(height: 8),
        Text(greetingPrompt, style: textTheme.headlineSmall),
        const SizedBox(height: 18),
        Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            for (final idea in ideas)
              SizedBox(
                width: 280,
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => onSelectRecipe(idea),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ChefImage(
                          query: idea.imageQuery,
                          category: 'recipe',
                          height: 148,
                          width: double.infinity,
                          borderRadius: BorderRadius.zero,
                        ),
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 8,
                            children: [
                              Text(idea.title, style: textTheme.titleMedium),
                              Text(
                                '${idea.cuisine} • ${idea.prepTime} • ${idea.difficulty}',
                                style: textTheme.labelMedium,
                              ),
                              if (idea.description.isNotEmpty)
                                Text(
                                  idea.description,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodyMedium,
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
