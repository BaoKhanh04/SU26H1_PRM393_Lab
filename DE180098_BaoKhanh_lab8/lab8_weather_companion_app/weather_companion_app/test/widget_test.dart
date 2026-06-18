import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_companion_app/main.dart';

void main() {
  setUp(() {
    // Mock SharedPreferences values for the widget tests
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Weather Companion Pro smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const WeatherCompanionApp());

    // Allow SharedPreferences initial load to complete and trigger setState
    await tester.pumpAndSettle();

    // Verify that our app displays the correct app bar title.
    expect(find.text('Weather Companion Pro'), findsOneWidget);

    // Verify that search city box is rendered.
    expect(find.text('Search city...'), findsOneWidget);
  });
}
