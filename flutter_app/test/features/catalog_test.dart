import 'dart:convert';
import 'dart:io';

import 'package:flutter_app/features/auth/providers/auth_provider.dart';
import 'package:flutter_app/features/favorites/providers/favorites_provider.dart';
import 'package:flutter_app/features/home/models/home_res.dart';
import 'package:flutter_app/features/home/presentation/home_screen.dart';
import 'package:flutter_app/features/home/presentation/home_sections.dart';
import 'package:flutter_app/features/store/data/store_repository.dart';
import 'package:flutter_app/features/store/presentation/store_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Catalog logic of the 2026-12 redesign (finder, store bar, home, favourites).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('finder cascade follows the sizes that exist', () {
    final sizes = [
      for (final s in ['205/55 R16', '205/60 R15', '185/65 R14']) sizeParts(s),
    ];
    expect(sizeParts('205/55 R16'), ['205', '55', '16']);
    expect(sizeParts('abc'), isEmpty);
    // a new width takes its first profile and rim
    expect(resizeSize(sizes, sizes[0], 0, '185'), ['185', '65', '14']);
    // a new profile keeps the width
    expect(resizeSize(sizes, sizes[0], 1, '60'), ['205', '60', '15']);
    // a combination that does not exist changes nothing
    expect(resizeSize(sizes, sizes[0], 1, '65'), sizes[0]);
    expect(sizeOptions(sizes, sizes[0], 0), ['205', '185']);
    expect(sizeOptions(sizes, sizes[0], 1), ['55', '60']);
    expect(sizeOptions(sizes, sizes[0], 2), ['16']);
  });

  test('store title size and sort select', () {
    const f = ProductFilters(width: 205, aspectRatio: 55, rimDiameter: 16);
    expect(storeSize(f), '205/55 R16');
    expect(storeSize(const ProductFilters(type: 'tire')), isNull);
    expect(storeSortValue(f), 'default');

    final stock = storeWithSort(f, 'stock');
    expect(storeSortValue(stock), 'stock');
    expect(stock.toQuery(1)['in_stock'], '1');
    expect(stock.toQuery(1)['width'], 205);

    final price = storeWithSort(stock, 'price');
    expect(storeSortValue(price), 'price');
    expect(price.toQuery(1).containsKey('in_stock'), isFalse);
    expect(
      storeWithSort(price, 'default').toQuery(1).containsKey('sort'),
      isFalse,
    );
  });

  test('home lists three buyable tyres, featured first, no duplicates', () {
    final home = HomeRes.fromJson(
      (jsonDecode(File('test/fixtures/home.json').readAsStringSync())
              as Map<String, dynamic>)['data']
          as Map<String, dynamic>,
    );
    final first = home.featured.first;
    final tyres = homeTyres(
      home.copyWith(
        featured: [
          first.copyWith(id: 1, stock: 0),
          first.copyWith(id: 2, type: 'battery'),
          first.copyWith(id: 3),
          first.copyWith(id: 4),
        ],
        top_sellers: [
          first.copyWith(id: 3),
          first.copyWith(id: 5),
          first.copyWith(id: 6),
        ],
      ),
    );
    expect(tyres.map((p) => p.id), [3, 4, 5]);
  });

  test('guest favourites stay on the device', () async {
    SharedPreferences.setMockInitialValues({'tm_fav': '[7]'});
    final c = ProviderContainer(
      overrides: [isLoggedInProvider.overrideWithValue(false)],
    );
    addTearDown(c.dispose);
    c.listen(favoritesProvider, (_, _) {});
    await c.read(favoritesProvider.notifier).ready;
    expect(c.read(favoritesProvider), {7});
    await c.read(favoritesProvider.notifier).toggle(9);
    await c.read(favoritesProvider.notifier).toggle(7);
    expect(c.read(favoritesProvider), {9});
    expect((await SharedPreferences.getInstance()).getString('tm_fav'), '[9]');
  });
}
