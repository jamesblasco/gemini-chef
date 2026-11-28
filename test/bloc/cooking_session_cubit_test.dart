import 'package:chef_gemini/models/cooking_state.dart';
import 'package:firebase_ai/firebase_ai.dart' show FunctionCall;
import 'package:flutter_test/flutter_test.dart';

import '../test_helpers.dart';

void main() {
  group('CookingSessionCubit', () {
    late ChefTestHarness harness;

    setUp(() {
      harness = ChefTestHarness();
    });

    tearDown(() async {
      await harness.dispose();
    });

    test('startSession transitions idle -> discovering', () async {
      expect(harness.cubit.state.phase, CookingPhase.idle);
      await harness.cubit.startSession();

      expect(harness.liveAiService.startSessionCalls, 1);
      expect(harness.cubit.state.phase, CookingPhase.discovering);
    });

    test('tool calls render recipe ideas, step, and spotlight', () async {
      await harness.liveAiService.emitToolCalls([
        FunctionCall('show_recipe_ideas', {
          'greetingPrompt': 'Olá! Pick a dish',
          'ideas': [
            {
              'id': 'bacalhau',
              'title': 'Bacalhau no Forno',
              'imageQuery': 'Portuguese Bacalhau no Forno',
            },
          ],
        }, id: 'c1'),
      ]);

      expect(harness.cubit.state.phase, CookingPhase.discovering);
      expect(harness.messageProcessor.mainSurface, isNotNull);
      expect(harness.liveAiService.sentToolResponses, hasLength(1));
      expect(harness.liveAiService.sentToolResponses.last.first.response['status'], 'rendered');

      await harness.liveAiService.emitToolCalls([
        FunctionCall('show_recipe_step', {
          'recipeTitle': 'Bacalhau no Forno',
          'stepNumber': 1,
          'totalSteps': 4,
          'title': 'Prep the potatoes',
          'instruction': 'Slice into 5mm rounds.',
        }, id: 'c2'),
      ]);

      expect(harness.cubit.state.phase, CookingPhase.cookingStep);
      expect(harness.cubit.state.currentStep?.stepNumber, 1);
      expect(harness.liveAiService.sentToolResponses.last.first.response['status'], 'rendered');

      await harness.liveAiService.emitToolCalls([
        FunctionCall('answer_culinary_question', {
          'topicTitle': 'Desalting cod',
          'summary': 'Soak in cold water 24-48h.',
          'whyItMattersForRecipe': 'Balances saltiness.',
        }, id: 'c3'),
      ]);

      expect(harness.cubit.state.phase, CookingPhase.techniqueSpotlight);
      expect(harness.messageProcessor.spotlightSurface, isNotNull);
      expect(harness.messageProcessor.mainSurface, isNotNull);

      harness.cubit.dismissSpotlight();
      expect(harness.cubit.state.phase, CookingPhase.cookingStep);
      expect(harness.messageProcessor.spotlightSurface, isNull);
    });

    test('toggleCamera updates state and delegates to service', () async {
      await harness.cubit.toggleCamera();
      expect(harness.cubit.state.isCameraActive, isTrue);
      expect(harness.liveAiService.lastCameraEnabled, isTrue);

      await harness.cubit.toggleCamera();
      expect(harness.cubit.state.isCameraActive, isFalse);
      expect(harness.liveAiService.lastCameraEnabled, isFalse);
    });

    test('toggleMicMute and sendTextPrompt delegate to LiveAiService', () async {
      expect(harness.cubit.state.isMicMuted, isFalse);
      harness.cubit.toggleMicMute();
      expect(harness.cubit.state.isMicMuted, isTrue);
      expect(harness.liveAiService.isMicMuted, isTrue);

      await harness.cubit.sendTextPrompt('  Next step  ');
      expect(harness.liveAiService.sentPrompts, ['Next step']);
    });
  });
}
