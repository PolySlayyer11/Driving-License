// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:driving_license_app/screens/home_screen.dart';

import 'package:driving_license_app/theme/app_theme.dart';

void main() {
  testWidgets('Home screen displays start button', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MaterialApp(
      home: HomeScreen(),
    ));

    // Verify that the start button and scroll view are displayed.
    expect(find.textContaining('Start Exam'), findsOneWidget);
    expect(find.byType(CustomScrollView), findsOneWidget);
  });

  test('AppTheme resolves category names case-insensitively', () {
    expect(AppTheme.categoryColor('GENERAL'), AppTheme.catGeneral);
    expect(AppTheme.categoryColor('  sign  '), AppTheme.catSign);
    expect(AppTheme.categoryLabel('PRIORITY'), 'អាទិភាព · Priority');
  });
}
