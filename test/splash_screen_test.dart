import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/screens/splash_screen.dart';

void main() {
  testWidgets('SplashScreen should display logo icon and title', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: SplashScreen(),
    ));

    // Allow animations to start
    await tester.pump();

    // Verify if icon exists
    expect(find.byIcon(Icons.hub_rounded), findsOneWidget);

    // Verify if title exists
    expect(find.text('Telemetria SaaS'), findsOneWidget);

    // Avança o relógio virtual para consumir o Future.delayed de 2.5s da SplashScreen
    await tester.pumpAndSettle(const Duration(seconds: 3));
  });
}
