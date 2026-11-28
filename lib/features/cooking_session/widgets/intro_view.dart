import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../theme/chef_theme.dart';
import '../bloc/bloc.dart';

const String _kAppCheckDebugToken = String.fromEnvironment(
  'APP_CHECK_DEBUG_TOKEN',
  defaultValue: '',
);

/// Centered launch view shown while [CookingPhase.idle].
class IntroView extends StatelessWidget {
  const IntroView({super.key});

  @override
  Widget build(BuildContext context) {
    final errorMessage = context.select((CookingSessionCubit cubit) => cubit.state.errorMessage);
    final colors = context.colors;
    final textTheme = context.textTheme;
    final showMissingTokenBanner = kDebugMode && _kAppCheckDebugToken.trim().isEmpty;

    return Center(
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 112,
                  height: 112,
                  child: FilledButton(
                    key: const Key('chef_play_button'),
                    onPressed: () => context.read<CookingSessionCubit>().startSession(),
                    style: FilledButton.styleFrom(
                      shape: const CircleBorder(),
                      backgroundColor: colors.primary,
                      foregroundColor: colors.onPrimary,
                      padding: EdgeInsets.zero,
                    ),
                    child: const Icon(Icons.play_arrow_rounded, size: 56),
                  ),
                ),
                const SizedBox(height: 28),
                Text('Chef Gemini', style: textTheme.headlineLarge),
                const SizedBox(height: 8),
                Text(
                  'Tap Play to start cooking live with voice, vision & A2UI',
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium,
                ),
                if (showMissingTokenBanner) ...[
                  const SizedBox(height: 20),
                  Container(
                    key: const Key('missing_app_check_token_banner'),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colors.outlineVariant),
                    ),
                    child: Text(
                      'App Check debug token missing. Copy workshop.env.example.json '
                      'to workshop.env.json, paste your token, and launch with '
                      '--dart-define-from-file=workshop.env.json.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ),
                ],
                if (errorMessage != null && errorMessage.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colors.errorContainer,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: colors.error),
                    ),
                    child: Text(
                      errorMessage,
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall?.copyWith(color: colors.onErrorContainer),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
