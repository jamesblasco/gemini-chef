import 'package:chef_gemini/features/cooking_session/view/view.dart';
import 'package:firebase_ai/firebase_ai.dart' show FunctionCall;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_helpers.dart';

void main() {
  testWidgets('ChefHomeScreen starts idle, connects on Play, and renders A2UI', (tester) async {
    final harness = ChefTestHarness();
    addTearDown(harness.dispose);

    await tester.pumpWidget(harness.wrapApp(const ChefHomeScreen()));

    expect(find.byKey(const Key('chef_play_button')), findsOneWidget);
    expect(find.text('Chef Gemini'), findsOneWidget);

    await tester.tap(find.byKey(const Key('chef_play_button')));
    await tester.pump();
    await tester.pump();

    expect(harness.liveAiService.startSessionCalls, 1);
    expect(find.byKey(const Key('live_voice_stage')), findsOneWidget);

    // Noisy-room mute toggle and text prompt fallback
    await tester.tap(find.byKey(const Key('mic_mute_toggle_button')));
    await tester.pump();
    expect(harness.liveAiService.isMicMuted, isTrue);

    await tester.enterText(find.byKey(const Key('voice_hud_text_input')), 'Make Bacalhau');
    await tester.tap(find.byKey(const Key('voice_hud_send_button')));
    await tester.pump();
    expect(harness.liveAiService.sentPrompts, ['Make Bacalhau']);

    await harness.liveAiService.emitToolCalls([
      FunctionCall('show_recipe_ideas', {
        'greetingPrompt': 'Olá! What shall we cook?',
        'ideas': [
          {
            'id': 'bacalhau',
            'title': 'Bacalhau no Forno',
            'cuisine': 'Portuguese',
            'prepTime': '45 min',
            'difficulty': 'Medium',
            'description': 'Traditional baked salted cod with potatoes.',
            'imageQuery': 'Portuguese Bacalhau no Forno',
          },
        ],
      }, id: 't1'),
    ]);
    await tester.pump();
    await tester.pump();

    expect(find.text('Bacalhau no Forno'), findsOneWidget);
    expect(find.byKey(const Key('camera_toggle_button')), findsOneWidget);
    expect(find.byKey(const Key('stop_session_button')), findsOneWidget);

    await tester.tap(find.byKey(const Key('stop_session_button')));
    await tester.pump();

    expect(find.byKey(const Key('chef_play_button')), findsOneWidget);
  });
}
