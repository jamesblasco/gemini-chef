import 'package:a2ui_flutter/a2ui_flutter.dart';
import 'package:a2ui_flutter/basic_catalog.dart';

import 'components/components.dart';

/// Custom A2UI catalog identifier derived from the standard v1.0 basic catalog.
const String chefCatalogId = 'https://chef-gemini.app/a2ui/chef_catalog/v1';

/// Builds Chef Gemini's hybrid A2UI catalog combining all standard
/// `basicCatalog()` v1.0 components with specialized culinary components.
CatalogImplementation buildChefCatalog() {
  final base = basicCatalog();
  return base.derive(
    catalogId: chefCatalogId,
    instructions:
        'Chef Gemini culinary A2UI catalog. Compose surfaces using basic '
        'layout primitives (List, Column, Row, Card, Text, Button, Divider) '
        'and rich culinary components (RecipeIdeaCarousel, IngredientsBoard, '
        'CookingStepCard, TechniqueSpotlightCard, RecipeCompletionCard).',
    addComponents: [
      recipeIdeaCarouselComponent(),
      ingredientsBoardComponent(),
      cookingStepCardComponent(),
      techniqueSpotlightCardComponent(),
      recipeCompletionCardComponent(),
    ],
  );
}
