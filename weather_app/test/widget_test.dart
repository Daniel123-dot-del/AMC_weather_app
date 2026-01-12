import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/main.dart';

void main() {
  testWidgets('Weather App basic UI test', (WidgetTester tester) async {
    // 1. Load the app
    await tester.pumpWidget(const MyApp());

    // 2. Verify the App Bar title exists
    expect(find.text('🌤️ Weather App'), findsOneWidget);

    // 3. Verify the Search button exists
    expect(find.text('Search'), findsOneWidget);

    // 4. Verify the initial city input field exists
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('Search field input test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // Enter "Manila" into the text field
    await tester.enterText(find.byType(TextField), 'Manila');

    // Check if text was entered
    expect(find.text('Manila'), findsOneWidget);

    // Tap the search button
    await tester.tap(find.byType(ElevatedButton));

    // Re-render the UI
    await tester.pump();
  });
}
