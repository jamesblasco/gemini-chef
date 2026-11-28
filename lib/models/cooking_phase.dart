/// Phases of a guided Chef Gemini cooking session.
enum CookingPhase {
  /// Initial launch screen showing only the Play button.
  idle,

  /// Connecting to the Gemini Live API session.
  connecting,

  /// Chef Gemini is welcoming the user and suggesting recipe ideas.
  discovering,

  /// Displaying ingredients with images and prep checklists.
  ingredientsPrep,

  /// Walking step-by-step through the selected recipe.
  cookingStep,

  /// Stacked mid-recipe digression card (e.g., explaining julienne cuts).
  techniqueSpotlight,

  /// Recipe finished; celebrating and wrapping up the Live session.
  completed,
}
