import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../models/cooking_state.dart';
import '../../../theme/chef_theme.dart';
import '../bloc/bloc.dart';

/// Floating Live Voice, Text Fallback & Camera HUD bar anchored at the bottom
/// of the stage. Includes mic mute and quick-prompt chips for noisy rooms.
class VoiceHud extends StatefulWidget {
  const VoiceHud({super.key});

  @override
  State<VoiceHud> createState() => _VoiceHudState();
}

class _VoiceHudState extends State<VoiceHud> {
  final TextEditingController _textController = TextEditingController();

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _submitText(CookingSessionCubit cubit) {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    _textController.clear();
    unawaited(cubit.sendTextPrompt(text));
  }

  String _statusLabel({
    required bool speaking,
    required bool isMicMuted,
    required CookingPhase phase,
    String? errorMessage,
  }) {
    if (errorMessage != null && errorMessage.isNotEmpty) return errorMessage;
    return switch (phase) {
      CookingPhase.connecting => 'Connecting to Chef Gemini live...',
      CookingPhase.completed => 'Recipe complete — Bom apetite!',
      _ when speaking => 'Chef Gemini is speaking...',
      _ when isMicMuted => 'Mic muted — type or tap a prompt',
      _ => 'Listening...',
    };
  }

  List<String> _quickPromptsFor(CookingPhase phase) {
    return switch (phase) {
      CookingPhase.discovering => const ['Make Bacalhau no Forno', 'Show me step 1'],
      CookingPhase.ingredientsPrep => const ["I'm ready for step 1"],
      CookingPhase.cookingStep => const ['Next step', 'Why desalt cod?'],
      CookingPhase.techniqueSpotlight => const ['Back to the recipe'],
      CookingPhase.idle || CookingPhase.connecting || CookingPhase.completed => const [],
    };
  }

  @override
  Widget build(BuildContext context) {
    final state = context.select(
      (CookingSessionCubit cubit) => (
        phase: cubit.state.phase,
        isMicMuted: cubit.state.isMicMuted,
        isCameraActive: cubit.state.isCameraActive,
        errorMessage: cubit.state.errorMessage,
      ),
    );
    final cubit = context.read<CookingSessionCubit>();
    final colors = context.colors;
    final quickPrompts = _quickPromptsFor(state.phase);
    final showTextFallback =
        state.phase != CookingPhase.connecting && state.phase != CookingPhase.completed;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: colors.surfaceContainer.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          Row(
            children: [
              Expanded(
                child: ValueListenableBuilder<bool>(
                  valueListenable: cubit.isModelSpeaking,
                  builder: (_, speaking, _) {
                    return Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: speaking
                                  ? [colors.secondary, colors.primary]
                                  : state.isMicMuted
                                  ? [colors.surfaceContainerHighest, colors.outline]
                                  : ChefTheme.listeningGradient,
                            ),
                          ),
                          child: Icon(
                            speaking
                                ? Icons.graphic_eq_rounded
                                : state.isMicMuted
                                ? Icons.mic_off_rounded
                                : Icons.mic_rounded,
                            color: colors.onPrimary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _statusLabel(
                              speaking: speaking,
                              isMicMuted: state.isMicMuted,
                              phase: state.phase,
                              errorMessage: state.errorMessage,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.bodyMedium?.copyWith(
                              color: state.errorMessage != null ? colors.error : colors.onSurface,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              IconButton(
                key: const Key('mic_mute_toggle_button'),
                tooltip: state.isMicMuted ? 'Unmute microphone' : 'Mute microphone',
                onPressed: cubit.toggleMicMute,
                icon: Icon(
                  state.isMicMuted ? Icons.mic_off_rounded : Icons.mic_none_rounded,
                  color: state.isMicMuted
                      ? colors.secondary
                      : colors.onSurface.withValues(alpha: 0.7),
                ),
              ),
              IconButton(
                key: const Key('camera_toggle_button'),
                tooltip: state.isCameraActive ? 'Turn off camera' : 'Turn on camera',
                onPressed: cubit.toggleCamera,
                icon: Icon(
                  state.isCameraActive ? Icons.videocam_rounded : Icons.videocam_off_outlined,
                  color: state.isCameraActive
                      ? colors.tertiary
                      : colors.onSurface.withValues(alpha: 0.7),
                ),
              ),
              IconButton(
                key: const Key('stop_session_button'),
                tooltip: 'End session',
                onPressed: () => cubit.stopSession(resetToIdle: true),
                icon: Icon(Icons.stop_circle_outlined, color: colors.error),
              ),
            ],
          ),
          if (showTextFallback) ...[
            if (quickPrompts.isNotEmpty)
              Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final prompt in quickPrompts)
                      ActionChip(
                        label: Text(prompt, style: context.textTheme.bodySmall),
                        onPressed: () => unawaited(cubit.sendTextPrompt(prompt)),
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
              ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('voice_hud_text_input'),
                    controller: _textController,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _submitText(cubit),
                    style: context.textTheme.bodyMedium?.copyWith(color: colors.onSurface),
                    decoration: InputDecoration(
                      hintText: 'No headphones? Type a message to Chef Gemini...',
                      hintStyle: context.textTheme.bodySmall,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      filled: true,
                      fillColor: colors.surfaceContainerHigh,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: colors.outlineVariant),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: colors.outlineVariant),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                IconButton(
                  key: const Key('voice_hud_send_button'),
                  tooltip: 'Send text prompt',
                  onPressed: () => _submitText(cubit),
                  icon: Icon(Icons.send_rounded, color: colors.primary),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
