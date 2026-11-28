/// A stacked mid-recipe digression spotlight (e.g., Julienne cut explanation).
class TechniqueSpotlightData {
  const TechniqueSpotlightData({
    required this.techniqueName,
    this.summary = '',
    this.whyBetterForRecipe = '',
    this.steps = const <String>[],
    this.comparisonWithAlternatives = '',
    required this.imageQuery,
  });

  factory TechniqueSpotlightData.fromJson(Map<String, dynamic> json) {
    final rawName = ((json['topicTitle'] ?? json['techniqueName']) as String?)?.trim();
    final safeName = (rawName != null && rawName.isNotEmpty) ? rawName : 'Culinary question';
    final rawWhy = ((json['whyItMattersForRecipe'] ?? json['whyBetterForRecipe']) as String?)
        ?.trim();
    final rawImageQuery = (json['imageQuery'] as String?)?.trim();
    final rawSteps = json['steps'];
    return TechniqueSpotlightData(
      techniqueName: safeName,
      summary: (json['summary'] as String?) ?? '',
      whyBetterForRecipe: rawWhy ?? '',
      steps: rawSteps is List
          ? rawSteps.map((e) => e.toString()).where((s) => s.isNotEmpty).toList()
          : const <String>[],
      comparisonWithAlternatives: (json['comparisonWithAlternatives'] as String?) ?? '',
      imageQuery: (rawImageQuery != null && rawImageQuery.isNotEmpty) ? rawImageQuery : safeName,
    );
  }

  final String techniqueName;
  final String summary;
  final String whyBetterForRecipe;
  final List<String> steps;
  final String comparisonWithAlternatives;
  final String imageQuery;

  Map<String, dynamic> toJson() => {
    'techniqueName': techniqueName,
    'summary': summary,
    'whyBetterForRecipe': whyBetterForRecipe,
    'steps': steps,
    'comparisonWithAlternatives': comparisonWithAlternatives,
    'imageQuery': imageQuery,
  };
}
