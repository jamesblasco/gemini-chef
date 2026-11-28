import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../models/cooking_state.dart';
import '../../../theme/chef_theme.dart';
import '../bloc/bloc.dart';
import '../widgets/widgets.dart';

/// Main shell screen for **Chef Gemini**.
class ChefHomeScreen extends StatelessWidget {
  const ChefHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isIdle = context.select(
      (CookingSessionCubit cubit) => cubit.state.phase == CookingPhase.idle,
    );
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.surfaceContainerLowest,
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.35),
            radius: 1.25,
            colors: [colors.surfaceContainerLow, colors.surfaceContainerLowest],
          ),
        ),
        child: SafeArea(
          child: isIdle ? const IntroView() : const CookingSessionView(),
        ),
      ),
    );
  }
}
