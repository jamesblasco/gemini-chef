import 'package:a2ui_flutter/a2ui_flutter.dart';
import 'package:a2ui_flutter/basic_catalog.dart';

// ignore: unused_import
import 'components/components.dart';

/// Custom A2UI catalog identifier derived from the standard v1.0 basic catalog.
const String chefCatalogId = 'https://chef-gemini.app/a2ui/chef_catalog/v1';

/// Builds Chef Gemini's hybrid A2UI catalog combining all standard
/// `basicCatalog()` v1.0 components with specialized culinary components.
CatalogImplementation buildChefCatalog() {
  // TODO(workshop-step-3): Derive `basicCatalog()` with `chefCatalogId` and
  // register all 5 culinary components (`recipeIdeaCarouselComponent()`,
  // `ingredientsBoardComponent()`, `cookingStepCardComponent()`,
  // `techniqueSpotlightCardComponent()`, `recipeCompletionCardComponent()`).
  return basicCatalog();
}
