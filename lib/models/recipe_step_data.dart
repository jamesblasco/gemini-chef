/// A single guided cooking step with visual cue and optional chef tip.
class RecipeStepData {
  const RecipeStepData({
    required this.stepNumber,
    required this.totalSteps,
    required this.title,
    required this.instruction,
    this.chefTip = '',
    required this.imageQuery,
    this.featuredTechnique,
  });

  factory RecipeStepData.fromJson(Map<String, dynamic> json) {
    final rawTitle = (json['title'] as String?)?.trim();
    final safeTitle = (rawTitle != null && rawTitle.isNotEmpty) ? rawTitle : 'Next step';
    final rawImageQuery = (json['imageQuery'] as String?)?.trim();
    return RecipeStepData(
      stepNumber: ((json['stepNumber'] as num?)?.toInt() ?? 1).clamp(1, 99),
      totalSteps: ((json['totalSteps'] as num?)?.toInt() ?? 5).clamp(1, 99),
      title: safeTitle,
      instruction: (json['instruction'] as String?) ?? '',
      chefTip: (json['chefTip'] as String?) ?? '',
      imageQuery: (rawImageQuery != null && rawImageQuery.isNotEmpty) ? rawImageQuery : safeTitle,
      featuredTechnique: json['featuredTechnique'] as String?,
    );
  }

  final int stepNumber;
  final int totalSteps;
  final String title;
  final String instruction;
  final String chefTip;
  final String imageQuery;
  final String? featuredTechnique;

  Map<String, dynamic> toJson() => {
    'stepNumber': stepNumber,
    'totalSteps': totalSteps,
    'title': title,
    'instruction': instruction,
    'chefTip': chefTip,
    'imageQuery': imageQuery,
    if (featuredTechnique != null) 'featuredTechnique': featuredTechnique,
  };
}
