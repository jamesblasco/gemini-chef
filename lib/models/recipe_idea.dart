/// A suggested recipe presented during discovery.
class RecipeIdea {
  const RecipeIdea({
    required this.id,
    required this.title,
    this.cuisine = 'Portuguese',
    this.prepTime = '30 min',
    this.difficulty = 'Medium',
    this.description = '',
    required this.imageQuery,
  });

  factory RecipeIdea.fromJson(Map<String, dynamic> json, {int index = 0}) {
    final rawTitle = (json['title'] as String?)?.trim();
    final safeTitle = (rawTitle != null && rawTitle.isNotEmpty)
        ? rawTitle
        : 'Chef Special ${index + 1}';
    final rawId = (json['id'] as String?)?.trim();
    final rawImageQuery = (json['imageQuery'] as String?)?.trim();
    return RecipeIdea(
      id: (rawId != null && rawId.isNotEmpty) ? rawId : 'recipe_$index',
      title: safeTitle,
      cuisine: (json['cuisine'] as String?) ?? 'Portuguese',
      prepTime: (json['prepTime'] as String?) ?? '30 min',
      difficulty: (json['difficulty'] as String?) ?? 'Medium',
      description: (json['description'] as String?) ?? '',
      imageQuery: (rawImageQuery != null && rawImageQuery.isNotEmpty) ? rawImageQuery : safeTitle,
    );
  }

  final String id;
  final String title;
  final String cuisine;
  final String prepTime;
  final String difficulty;
  final String description;
  final String imageQuery;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'cuisine': cuisine,
    'prepTime': prepTime,
    'difficulty': difficulty,
    'description': description,
    'imageQuery': imageQuery,
  };
}
