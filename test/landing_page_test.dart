import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_water/screens/landing_page.dart';

void main() {
  testWidgets('visitors can learn about the platform and open its presentation',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LandingPage()));

    expect(find.text('Smarter water management, all in one place.'), findsOneWidget);
    expect(find.text('Sign in to the platform'), findsOneWidget);
    expect(find.text('Water well management'), findsOneWidget);
    expect(find.text('Financial management'), findsOneWidget);
    expect(find.text('Reports & analytics'), findsOneWidget);

    await tester.ensureVisible(find.text('View Featured Product'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View Featured Product'));
    await tester.pumpAndSettle();

    expect(find.text('About the Platform'), findsOneWidget);
    expect(find.text('Key Features'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Smarter water management, all in one place.'), findsOneWidget);
  });

  testWidgets('landing page fits a narrow screen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: LandingPage()));
    await tester.ensureVisible(find.text('View Featured Product'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Web Summit Qatar 2027'), findsOneWidget);
  });
}
