import 'dart:async';

import 'package:a2ui_flutter/a2ui_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../models/cooking_state.dart';
import '../../../theme/chef_theme.dart';
import '../bloc/bloc.dart';
import 'cooking_step_card.dart';
import 'voice_hud.dart';

/// Renders the active A2UI surfaces (`main_recipe_surface` and optional
/// stacked `spotlight_surface`) above the floating [VoiceHud].
///
/// Before A2UI surfaces are wired (Steps 1–2 of the workshop), gracefully shows
/// a live voice stage or renders [CookingStepCard] directly when a step arrives.
class CookingSessionView extends StatelessWidget {
  const CookingSessionView({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CookingSessionCubit>();
    final messageProcessor = cubit.messageProcessor;
    final state = context.select(
      (CookingSessionCubit c) => (
        phase: c.state.phase,
        activeRecipeTitle: c.state.activeRecipeTitle,
        currentStep: c.state.currentStep,
      ),
    );

    return Column(
      children: [
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: ValueListenableBuilder<int>(
                valueListenable: messageProcessor.surfaceVersion,
                builder: (context, _, _) {
                  final mainSurface = messageProcessor.mainSurface;
                  final spotlightSurface = messageProcessor.spotlightSurface;

                  if (mainSurface == null) {
                    if (state.phase == CookingPhase.connecting) {
                      return const _ConnectingView();
                    }
                    if (state.currentStep != null) {
                      final step = state.currentStep!;
                      return SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                        child: CookingStepCard(
                          recipeTitle: state.activeRecipeTitle.isEmpty
                              ? 'Chef Gemini Recipe'
                              : state.activeRecipeTitle,
                          step: step,
                          onViewIngredients: () => unawaited(
                            cubit.sendTextPrompt('What ingredients do I need for this recipe?'),
                          ),
                          onAskTechnique: (technique) => unawaited(
                            cubit.sendTextPrompt('Explain the technique: $technique'),
                          ),
                          onPreviousStep: () => unawaited(
                            cubit.sendTextPrompt('Go back to step ${step.stepNumber - 1}.'),
                          ),
                          onNextStep: () => unawaited(
                            cubit.sendTextPrompt('Show me step ${step.stepNumber + 1}.'),
                          ),
                          onFinishRecipe: () => unawaited(
                            cubit.sendTextPrompt('I finished the last step!'),
                          ),
                        ),
                      );
                    }
                    return const _LiveVoiceStage();
                  }

                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                        child: A2uiSurface(
                          key: ValueKey('main_${mainSurface.id}'),
                          surface: mainSurface,
                        ),
                      ),
                      if (spotlightSurface != null)
                        Positioned.fill(
                          child: Container(
                            color: context.colors.scrim.withValues(alpha: 0.72),
                            alignment: Alignment.center,
                            padding: const EdgeInsets.all(20),
                            child: SingleChildScrollView(
                              child: A2uiSurface(
                                key: ValueKey('spotlight_${spotlightSurface.id}'),
                                surface: spotlightSurface,
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: const VoiceHud(),
        ),
      ],
    );
  }
}

class _ConnectingView extends StatelessWidget {
  const _ConnectingView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          const CircularProgressIndicator(),
          Text(
            'Connecting to Chef Gemini live...',
            textAlign: TextAlign.center,
            style: context.textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}

class _LiveVoiceStage extends StatelessWidget {
  const _LiveVoiceStage();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Card(
          key: const Key('live_voice_stage'),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                Icon(Icons.record_voice_over_rounded, size: 40, color: colors.primary),
                Text('Chef Gemini is live', style: textTheme.headlineSmall),
                Text(
                  'Talk naturally to start cooking, or use the text bar below if you are in a noisy room.',
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
