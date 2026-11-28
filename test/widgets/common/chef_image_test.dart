import 'package:chef_gemini/widgets/common/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_helpers.dart';

void main() {
  testWidgets('ChefImage renders culinary placeholder when unavailable', (tester) async {
    final service = FakeImageGenerationService();
    addTearDown(service.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChefImage(
            query: 'Bacalhau no Forno',
            category: 'recipe',
            height: 160,
            width: 240,
            imageService: service,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byIcon(Icons.restaurant_rounded), findsOneWidget);
    expect(find.text('Bacalhau no Forno'), findsOneWidget);
  });
}
