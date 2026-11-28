import 'package:flutter/material.dart';

import '../../../models/cooking_state.dart';
import '../../../theme/chef_theme.dart';
import '../../../widgets/common/common.dart';

/// Interactive ingredients preparation checklist with progress counter.
class IngredientsBoard extends StatelessWidget {
  const IngredientsBoard({
    super.key,
    required this.recipeTitle,
    required this.summary,
    required this.ingredients,
    required this.onToggleIngredient,
    required this.onStartCooking,
  });

  final String recipeTitle;
  final String summary;
  final List<IngredientItem> ingredients;
  final void Function(IngredientItem item) onToggleIngredient;
  final VoidCallback onStartCooking;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;
    final checkedCount = ingredients.where((i) => i.isChecked).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            Text(
              'INGREDIENTS • $checkedCount/${ingredients.length} READY',
              style: textTheme.labelSmall,
            ),
            Text(recipeTitle, style: textTheme.headlineSmall),
            if (summary.isNotEmpty) Text(summary, style: textTheme.bodyMedium),
          ],
        ),
        for (final item in ingredients)
          Card(
            margin: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: item.isChecked
                    ? colors.tertiary.withValues(alpha: 0.5)
                    : colors.outlineVariant,
              ),
            ),
            child: ListTile(
              onTap: () => onToggleIngredient(item),
              leading: ChefImage(
                query: item.imageQuery,
                category: 'ingredient',
                width: 48,
                height: 48,
                borderRadius: BorderRadius.circular(10),
              ),
              title: Text(
                item.name,
                style: TextStyle(
                  color: item.isChecked ? colors.onSurfaceVariant : colors.onSurface,
                  fontWeight: FontWeight.w600,
                  decoration: item.isChecked ? TextDecoration.lineThrough : null,
                ),
              ),
              subtitle: Text(
                [
                  if (item.quantityLabel.isNotEmpty) item.quantityLabel,
                  if (item.notes.isNotEmpty) item.notes,
                ].join(' — '),
                style: textTheme.bodySmall,
              ),
              trailing: Icon(
                item.isChecked ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                color: item.isChecked ? colors.tertiary : colors.outline,
              ),
            ),
          ),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: onStartCooking,
            icon: const Icon(Icons.local_fire_department_rounded),
            label: const Text('Start step-by-step cooking'),
            style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
          ),
        ),
      ],
    );
  }
}
