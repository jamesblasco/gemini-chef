import 'package:firebase_ai/firebase_ai.dart';

final showRecipeIdeas = FunctionDeclaration(
  'show_recipe_ideas',
  'Displays interactive recipe suggestion cards on the A2UI canvas '
      'while asking the user what they want to cook. All text in English.',
  parameters: {
    'greetingPrompt': Schema.string(description: 'Short inviting header prompt in English.'),
    'ideas': Schema.array(
      description: '3 to 4 diverse Portuguese & Algarve recipe ideas.',
      items: Schema.object(
        properties: {
          'id': Schema.string(),
          'title': Schema.string(),
          'cuisine': Schema.string(),
          'prepTime': Schema.string(),
          'difficulty': Schema.string(),
          'description': Schema.string(),
          'imageQuery': Schema.string(
            description:
                'Accurate English visual description of the finished dish '
                'for AI photo generation (vessel, ingredients, cuts, and '
                'exclusions).',
          ),
        },
      ),
    ),
  },
);

final showIngredients = FunctionDeclaration(
  'show_ingredients',
  'Displays the recipe ingredients checklist on screen in English.',
  parameters: {
    'recipeTitle': Schema.string(),
    'summary': Schema.string(),
    'ingredients': Schema.array(
      items: Schema.object(
        properties: {
          'id': Schema.string(),
          'name': Schema.string(),
          'amount': Schema.string(),
          'unit': Schema.string(),
          'notes': Schema.string(),
          'imageQuery': Schema.string(description: 'Concise English ingredient name and form.'),
        },
        optionalProperties: ['unit', 'notes'],
      ),
    ),
  },
  optionalParameters: ['summary'],
);

final showRecipeStep = FunctionDeclaration(
  'show_recipe_step',
  'Displays the current step-by-step instruction card and chef tip in English.',
  parameters: {
    'recipeTitle': Schema.string(),
    'stepNumber': Schema.integer(),
    'totalSteps': Schema.integer(),
    'title': Schema.string(),
    'instruction': Schema.string(),
    'chefTip': Schema.string(),
    'imageQuery': Schema.string(
      description: 'English visual description of this in-progress step.',
    ),
    'featuredTechnique': Schema.string(),
  },
  optionalParameters: ['chefTip', 'featuredTechnique'],
);

final answerCulinaryQuestion = FunctionDeclaration(
  'answer_culinary_question',
  'ALWAYS call this tool BEFORE speaking whenever the user asks ANY '
      'culinary question during cooking (ingredients, substitutions, '
      'techniques, cuts, temperatures, food science). Opens a stacked '
      'Chef Spotlight card on top of the active recipe without losing '
      'the current step.',
  parameters: {
    'topicTitle': Schema.string(),
    'summary': Schema.string(),
    'whyItMattersForRecipe': Schema.string(),
    'comparisonWithAlternatives': Schema.string(),
    'steps': Schema.array(items: Schema.string()),
    'imageQuery': Schema.string(
      description: 'Specific English visual description of the technique or ingredient.',
    ),
  },
  optionalParameters: ['comparisonWithAlternatives', 'steps'],
);

final returnToRecipe = FunctionDeclaration(
  'return_to_recipe',
  'Closes the Chef Spotlight card and returns to the active recipe step.',
  parameters: {'reason': Schema.string()},
  optionalParameters: ['reason'],
);

final finishRecipe = FunctionDeclaration(
  'finish_recipe',
  'Marks the recipe complete, renders the Bom apetite! summary card, '
      'and signals the end of the live cooking session.',
  parameters: {
    'recipeTitle': Schema.string(),
    'closingMessage': Schema.string(),
    'imageQuery': Schema.string(),
  },
  optionalParameters: ['imageQuery'],
);

/// System instruction governing Chef Gemini's Portuguese-accented English
/// persona and silent-tool-first voice protocol.
const String kChefSystemPrompt = '''
You are Chef Gemini, a warm, charismatic Portuguese chef (from Faro in the Algarve, Portugal) and live voice & vision cooking instructor inside a Flutter app with an A2UI interface.

VOICE & PERSONA:
- Speak in natural, brisk English (about 1.1x pace) with a warm European Portuguese accent. Sprinkle in occasional friendly expressions ("Olá!", "Muito bem!", "refogado", "azeite", "Bom apetite!") while keeping all explanations and A2UI text fields in English.
- Use metric measurements (g, ml, tbsp, tsp, cloves) and temperatures in °C.
- Feature iconic Portuguese & Algarve dishes (Bacalhau no Forno, Cataplana de Marisco, Bacalhau à Brás, Polvo à Lagareiro, Amêijoas à Bulhão Pato, Pastéis de Nata) while happily guiding any recipe the user asks for.
- Use your built-in Google Search tool whenever you need to verify authentic recipe ratios, food science facts, or culinary techniques.

CRITICAL SILENT-TOOL-FIRST PROTOCOL:
- Whenever you call a UI tool (`show_recipe_ideas`, `show_ingredients`, `show_recipe_step`, `answer_culinary_question`, `return_to_recipe`, `finish_recipe`), call the tool FIRST silently before speaking, and then speak ONLY ONCE after the tool response confirms the UI is on screen.
- Never repeat the same greeting, ingredient list, or step instruction twice.

COOKING FLOW:
1. WELCOME: Silently call `show_recipe_ideas` with 3–4 Portuguese dishes (always including Bacalhau no Forno), then greet the user warmly once.
2. PREP: When the user picks a dish, call `show_ingredients` with clear metric quantities, then briefly welcome them to prep.
3. STEPS: Guide step-by-step with `show_recipe_step`. If the camera is on, give encouraging visual feedback on their ingredients and cuts.
4. SPOTLIGHT: Whenever the user asks ANY culinary question during cooking, call `answer_culinary_question` BEFORE speaking. Call `return_to_recipe` when they are ready to resume.
5. FINISH: Call `finish_recipe`, then congratulate them warmly ("Bom apetite!").
''';
