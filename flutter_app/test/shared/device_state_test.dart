import 'package:flutter_app/core/providers/device_state.dart';
import 'package:flutter_app/features/cart/models/apply_offer_result.dart';
import 'package:flutter_app/features/cart/models/customer_cart.dart';
import 'package:flutter_app/features/cart/providers/cart_provider.dart';
import 'package:flutter_app/shared/sheets/my_car_sheet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeCart extends CartNotifier {
  _FakeCart(this.cart);
  final CustomerCart cart;
  final applied = <String>[];

  @override
  Future<CustomerCart> build() async => cart;

  @override
  ApplyOfferResult? get appliedOffer => null;

  @override
  Future<String?> applyOffer(String code, {int? governorateId}) async {
    applied.add(code);
    return 'rejected';
  }

  void change(CustomerCart next) => state = AsyncData(next);
}

SeenProduct _seen(int id) =>
    SeenProduct(id: id, name: 'p$id', size: '205/55 R16', image: '');

void main() {
  test('my car is saved on the device and read back', () async {
    SharedPreferences.setMockInitialValues({});
    final a = ProviderContainer();
    a
        .read(myCarProvider.notifier)
        .set(
          const TmCar(
            make: 'Toyota',
            model: 'Corolla',
            year: '2022',
            size: '205/55 R16',
          ),
        );
    await Future<void>.delayed(Duration.zero);
    a.dispose();

    final b = ProviderContainer();
    addTearDown(b.dispose);
    expect(b.read(myCarProvider), isNull); // loads asynchronously
    await Future<void>.delayed(Duration.zero);
    expect(b.read(myCarProvider)?.label, 'Toyota Corolla 2022');

    b.read(myCarProvider.notifier).set(null);
    await Future<void>.delayed(Duration.zero);
    expect((await SharedPreferences.getInstance()).getString('tm_car'), isNull);
  });

  test('recently viewed keeps the last 5, newest first, no duplicates', () {
    SharedPreferences.setMockInitialValues({});
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final n = c.read(recentlyViewedProvider.notifier);
    for (var i = 1; i <= 6; i++) {
      n.add(_seen(i));
    }
    n.add(_seen(4));
    expect(c.read(recentlyViewedProvider).map((e) => e.id), [4, 6, 5, 3, 2]);
  });

  test('size text becomes store filters', () {
    final f = filtersForSize('205/55 R16');
    expect([f.width, f.aspectRatio, f.rimDiameter], [205, 55, 16]);
    expect(filtersForSize('n/a').width, isNull);
  });

  test('activated coupon is re-applied once per cart change', () async {
    SharedPreferences.setMockInitialValues({});
    const cart = CustomerCart(id: 1, subtotal: 100, items_count: 1);
    final fake = _FakeCart(cart);
    final c = ProviderContainer(
      overrides: [cartProvider.overrideWith(() => fake)],
    );
    addTearDown(c.dispose);
    c.listen(couponSyncProvider, (_, _) {});
    await c.read(cartProvider.future);
    expect(fake.applied, isEmpty); // no coupon yet

    c.read(couponProvider.notifier).set('MAX5');
    await Future<void>.delayed(Duration.zero);
    expect(fake.applied, ['MAX5']);

    // a rejected code is not retried for the same cart
    fake.change(cart);
    await Future<void>.delayed(Duration.zero);
    expect(fake.applied, ['MAX5']);

    fake.change(cart.copyWith(subtotal: 200, items_count: 2));
    await Future<void>.delayed(Duration.zero);
    expect(fake.applied, ['MAX5', 'MAX5']);
  });
}
