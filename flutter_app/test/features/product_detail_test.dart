import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_app/core/utils/format.dart';
import 'package:flutter_app/features/cart/models/customer_cart.dart';
import 'package:flutter_app/features/cart/providers/cart_provider.dart';
import 'package:flutter_app/features/favorites/providers/favorites_provider.dart';
import 'package:flutter_app/features/product/data/product_repository.dart';
import 'package:flutter_app/features/product/models/product.dart';
import 'package:flutter_app/features/product/models/tm_review.dart';
import 'package:flutter_app/features/product/presentation/product_detail_screen.dart';
import 'package:flutter_app/features/product/presentation/product_logic.dart';
import 'package:flutter_app/features/product/presentation/write_review_sheet.dart';
import 'package:flutter_app/features/settings/data/public_settings_repository.dart';
import 'package:flutter_app/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NoFavorites extends FavoritesNotifier {
  @override
  Set<int> build() => {};
}

class _EmptyCart extends CartNotifier {
  @override
  Future<CustomerCart> build() async =>
      const CustomerCart(id: 1, subtotal: 0, items_count: 0);
}

const _gauge = AddonProduct(id: 99, name: 'Gauge', price: 12000, stock: 3);

Product _product({int stock = 8, num price = 62500}) => Product.fromJson(
  (jsonDecode(File('test/fixtures/product.json').readAsStringSync())
          as Map<String, dynamic>)['data']
      as Map<String, dynamic>,
).copyWith(stock: stock, in_stock: stock > 0, effective_price: price);

Future<void> _pump(
  WidgetTester tester,
  Product p, {
  List<Product> related = const [],
  ProductVideo? video,
}) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        favoritesProvider.overrideWith(_NoFavorites.new),
        cartProvider.overrideWith(_EmptyCart.new),
        productDetailProvider.overrideWith((ref, id) async => p),
        productVideoProvider.overrideWith((ref, id) async => video),
        relatedProductsProvider.overrideWith((ref, id) async => related),
        productExperiencesProvider.overrideWith(
          (ref, key) async => <TmReview>[],
        ),
        publicSettingsProvider.overrideWith(
          (ref) async => const PublicSettings(addonProduct: _gauge),
        ),
      ],
      child: const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ProductDetailScreen(productId: 1),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  test('quantity options, fitting line and selection total follow the web', () {
    expect(qtyOptions(56), [1, 2, 4]);
    expect(qtyOptions(3), [1, 2]);
    expect(qtyOptions(0), isEmpty);
    expect(fitLine(4, 56), FitLine.included);
    expect(fitLine(1, 56), FitLine.free);
    expect(fitLine(2, 3), FitLine.left);

    final p = _product();
    expect(selectionTotal(p, 4), 250000);
    expect(selectionTotal(p, 2, addon: _gauge), 137000);
    expect(addonFor(p, _gauge), _gauge);
    expect(addonFor(_product(stock: 0), _gauge), isNull);
    expect(addonFor(p.copyWith(type: 'battery'), _gauge), isNull);
    expect(addonFor(p.copyWith(id: 99), _gauge), isNull);
  });

  test('description becomes headings, paragraphs and bullet lists', () {
    final d = describe(
      '## Title\r\nIntro <b>text</b>\n\nSecond\n- one\n- two\n'
      'After ▪ three • four',
    );
    expect(d.map((b) => b.kind), ['h', 'p', 'p', 'ul', 'p', 'ul']);
    expect(d[0].lines, ['Title']);
    expect(d[1].lines, ['Intro  text']);
    expect(d[2].lines, ['Second']);
    expect(d[3].lines, ['one', 'two']);
    expect(d[4].lines, ['After']);
    expect(d[5].lines, ['three', 'four']);
    expect(describe(''), isEmpty);
  });

  test(
    'review media is checked by kind; a media kind without a file is text',
    () {
      expect(reviewFileOk('photo', '/a/b.JPG'), isTrue);
      expect(reviewFileOk('video', '/a/b.jpg'), isFalse);
      expect(reviewFileOk('video', '/a/b.mp4'), isTrue);
      expect(reviewFileOk('chat', null), isFalse);
      final r = TmReview.fromJson({'id': 1, 'rating': 4, 'kind': 'photo'});
      expect(r.kind, 'text');
      expect(r.name, '');
    },
  );

  testWidgets('buyable tyre: quantity and gauge change the total', (
    tester,
  ) async {
    await _pump(tester, _product());
    expect(tester.takeException(), isNull);
    expect(find.text('Buy now'), findsNWidgets(2)); // decision + pinned bar
    expect(find.text(formatIqd(62500)), findsWidgets);

    await tester.tap(find.widgetWithText(InkWell, '4').first);
    await tester.pump();
    expect(find.text(formatIqd(250000)), findsNWidgets(2));

    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    expect(find.text(formatIqd(262000)), findsNWidgets(2));
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('out of stock: no buy buttons, alert + WhatsApp', (tester) async {
    await _pump(tester, _product(stock: 0));
    expect(tester.takeException(), isNull);
    expect(find.text('Buy now'), findsNothing);
    expect(find.text('Add to cart'), findsNothing);
    expect(find.byType(Checkbox), findsNothing);
    expect(find.text('Notify me when available'), findsNWidgets(2));
    expect(find.text('Ask an expert'), findsOneWidget);
    expect(find.text('Available now in the same size'), findsNothing);
  });

  testWidgets('in stock without a price: ask about the price, no alert', (
    tester,
  ) async {
    await _pump(tester, _product(price: 0));
    expect(tester.takeException(), isNull);
    expect(find.text('Buy now'), findsNothing);
    expect(find.text('Notify me when available'), findsNothing);
    expect(find.text('Price not listed yet'), findsOneWidget);
    expect(find.text('Ask about the price'), findsNWidgets(2)); // + pinned bar
    await tester.tap(find.text('Ask about the price').first);
    await tester.pumpAndSettle();
    expect(find.textContaining(', what is the price?'), findsOneWidget);
  });

  testWidgets('sold-out tyre lists buyable tyres of the same size', (
    tester,
  ) async {
    final p = _product(stock: 0);
    final same = p.copyWith(
      id: 501,
      name: 'Same Size',
      stock: 4,
      in_stock: true,
    );
    await _pump(
      tester,
      p,
      related: [
        same,
        same.copyWith(id: 502, name: 'No Price', effective_price: 0),
        same.copyWith(id: 503, name: 'Sold Out', stock: 0, in_stock: false),
        same.copyWith(id: 504, name: 'A Battery', type: 'battery'),
      ],
      video: const ProductVideo('https://example.com/v.mp4', null),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Available now in the same size'), findsOneWidget);
    expect(find.text('Same Size'), findsOneWidget);
    for (final name in ['No Price', 'Sold Out', 'A Battery']) {
      expect(find.text(name), findsNothing);
    }
    // the film thumbnail sits in the gallery
    expect(find.bySemanticsLabel('Product video'), findsWidgets);
  });
}
