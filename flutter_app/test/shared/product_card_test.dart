import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_app/core/utils/format.dart';
import 'package:flutter_app/features/favorites/providers/favorites_provider.dart';
import 'package:flutter_app/features/product/models/product.dart';
import 'package:flutter_app/l10n/app_localizations.dart';
import 'package:flutter_app/shared/widgets/product_grid.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeFavorites extends FavoritesNotifier {
  @override
  Set<int> build() => {1};
}

Product _product({bool buyable = true}) {
  final json = jsonDecode(
    File('test/fixtures/products.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final p = Product.fromJson(
    (json['data'] as List).first as Map<String, dynamic>,
  );
  return p.copyWith(
    name: 'Bridgestone Turanza T005 Extra Long Product Name For Wrapping Test',
    type: 'tire',
    price: 1250000,
    sale_price: 990000,
    effective_price: 990000,
    has_discount: true,
    in_stock: buyable,
    stock: buyable ? 8 : 0,
    images: [],
    primary_image: null,
  );
}

Future<void> _pump(WidgetTester tester, bool rtl, List<Product> products) {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = const Size(360, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return tester.pumpWidget(
    ProviderScope(
      overrides: [favoritesProvider.overrideWith(_FakeFavorites.new)],
      child: MaterialApp(
        locale: Locale(rtl ? 'ar' : 'en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child!,
        ),
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverProductGrid(products: products),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

void main() {
  for (final rtl in [false, true]) {
    testWidgets(
      'ProductCard fits at 360 width, 1.3 text scale (${rtl ? 'RTL' : 'LTR'})',
      (tester) async {
        await _pump(tester, rtl, [_product(), _product(buyable: false)]);
        await tester.pump();
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('buyable card sells, unavailable card only alerts', (
    tester,
  ) async {
    appLanguageCode = 'en';
    addTearDown(() => appLanguageCode = 'ar');
    await _pump(tester, false, [_product()]);
    await tester.pump();
    expect(find.text('990,000 IQD'), findsOneWidget);
    expect(find.text('1,250,000 IQD'), findsOneWidget);
    expect(find.text('In stock'), findsOneWidget);
    expect(find.text('Add to cart'), findsOneWidget);
    expect(find.text('Choose quantity'), findsOneWidget);
    expect(find.text('+ Compare'), findsOneWidget);

    await _pump(tester, false, [_product(buyable: false)]);
    await tester.pump();
    expect(find.text('Out of stock'), findsOneWidget);
    expect(find.text('Add to cart'), findsNothing);
    expect(find.text('Choose quantity'), findsNothing);
    expect(find.text('Details'), findsOneWidget);
    expect(find.text('Notify me when available'), findsOneWidget);

    // in stock without a price: still "in stock", asks on WhatsApp
    await _pump(tester, false, [
      _product().copyWith(effective_price: 0, has_discount: false),
    ]);
    await tester.pump();
    expect(find.text('In stock'), findsOneWidget);
    expect(find.text('Price not listed yet'), findsOneWidget);
    expect(find.text('Notify me when available'), findsNothing);
    await tester.tap(find.text('Ask about the price'));
    await tester.pumpAndSettle();
    expect(find.textContaining(', what is the price?'), findsOneWidget);
  });
}
