import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_water/features/featured_product/featured_product_page.dart';
import 'package:my_water/widgets/featured_product_banner.dart';

void main() {
  testWidgets('banner shows the Web Summit Qatar 2027 offer before login',
      (tester) async {
    bool tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FeaturedProductBanner(
            onTap: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('FEATURED PRODUCT'), findsOneWidget);
    expect(find.text('Web Summit Qatar 2027'), findsOneWidget);
    expect(find.text('AZAL Water Management Platform'), findsOneWidget);
    expect(find.text('View Featured Product'), findsOneWidget);

    await tester.tap(find.text('View Featured Product'));
    await tester.pump();

    expect(tapped, isTrue);
  });

  testWidgets('featured product page renders without any login',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: FeaturedProductPage(),
      ),
    );

    expect(find.text('Web Summit Qatar 2027'), findsOneWidget);
    expect(find.text('AZAL Water Management Platform'), findsOneWidget);
    expect(find.text('About the Platform'), findsOneWidget);
  });
}
