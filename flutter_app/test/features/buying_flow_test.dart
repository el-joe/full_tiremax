import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_app/core/models/branch.dart';
import 'package:flutter_app/core/models/governorate.dart';
import 'package:flutter_app/core/utils/format.dart';
import 'package:flutter_app/features/cart/models/apply_offer_result.dart';
import 'package:flutter_app/features/cart/models/cart_item.dart';
import 'package:flutter_app/features/cart/models/cart_product.dart';
import 'package:flutter_app/features/cart/models/customer_cart.dart';
import 'package:flutter_app/features/cart/presentation/cart_screen.dart';
import 'package:flutter_app/features/cart/providers/cart_provider.dart';
import 'package:flutter_app/features/checkout/data/checkout_math.dart';
import 'package:flutter_app/features/checkout/data/checkout_repository.dart';
import 'package:flutter_app/features/checkout/models/payment_method.dart';
import 'package:flutter_app/features/checkout/presentation/checkout_screen.dart';
import 'package:flutter_app/features/checkout/providers/checkout_draft.dart';
import 'package:flutter_app/features/orders/data/orders_repository.dart';
import 'package:flutter_app/features/orders/models/order.dart';
import 'package:flutter_app/features/orders/presentation/order_confirmation_screen.dart';
import 'package:flutter_app/features/orders/presentation/track_order_screen.dart';
import 'package:flutter_app/features/orders/providers/orders_provider.dart';
import 'package:flutter_app/features/settings/data/public_settings_repository.dart';
import 'package:flutter_app/l10n/app_localizations.dart';
import 'package:flutter_app/shared/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _json(String f) =>
    jsonDecode(File('test/fixtures/$f').readAsStringSync())
        as Map<String, dynamic>;

CustomerCart _cart({int lines = 3}) {
  final p = _json('product.json')['data'] as Map<String, dynamic>;
  final product = CartProduct.fromJson({
    ...p,
    'type': 'tire',
    'short_description': p['short_description'] ?? 'desc',
    'effective_price': p['effective_price'] ?? p['price'],
  });
  final items = [
    for (var i = 1; i <= lines; i++)
      CartItem(
        id: i,
        product_id: product.id,
        product: product,
        quantity: i,
        unit_price: 100000,
        total: 100000.0 * i,
      ),
  ];
  final qty = items.fold(0, (n, i) => n + i.quantity);
  return CustomerCart(
    id: 1,
    items: items,
    subtotal: 100000 * qty,
    items_count: qty,
  );
}

class _FakeCart extends CartNotifier {
  _FakeCart(this.cart, [this.offer]);
  final CustomerCart cart;
  final ApplyOfferResult? offer;
  @override
  ApplyOfferResult? get appliedOffer => offer;
  @override
  Future<CustomerCart> build() async => cart;
  @override
  Future<void> refresh() async {}
  @override
  Future<String?> applyOffer(String code, {int? governorateId}) async => null;
}

Order _order({bool guest = true, String type = 'delivery'}) => Order(
  id: 7,
  reference: 'ORD-12345',
  type: type,
  status: 'pending',
  payment_method: 'cod',
  payment_status: 'pending',
  subtotal: 600000,
  discount: 0,
  shipping_fee: 5000,
  installation_fee: 0,
  total: 605000,
  customer_name: 'Ali',
  customer_phone: '07700000000',
  shipping_address:
      'Basra, Street 1 with a rather long address line to test wrapping',
  placed_at: '2030-01-01T10:00:00Z',
  is_guest: guest,
  items: [
    for (var i = 0; i < 3; i++)
      OrderItem(
        id: i,
        product_id: 1,
        product_name: 'Michelin Pilot Sport 4 SUV 255/45 R20 105Y XL',
        product_sku: 'SKU$i',
        quantity: 2,
        unit_price: 100000,
        total: 200000,
      ),
  ],
);

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  required bool rtl,
  List<Override> overrides = const [],
  Map<String, Object> prefs = const {},
  double height = 640,
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  appLanguageCode = rtl ? 'ar' : 'en';
  addTearDown(() => appLanguageCode = 'ar');
  tester.view.physicalSize = Size(360, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        publicSettingsProvider.overrideWith(
          (ref) async => const PublicSettings(installationFeePerTire: 5000),
        ),
        ...overrides,
      ],
      child: MaterialApp(
        locale: Locale(rtl ? 'ar' : 'en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child!,
        ),
        home: home,
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

void main() {
  final branches = (_json('branches.json')['data'] as List)
      .map((e) => Branch.fromJson(e as Map<String, dynamic>))
      .toList();
  const gov = Governorate(
    id: 1,
    code: 'BGD',
    name: 'Baghdad',
    is_basra: false,
    shipping_fee: 25000,
  );
  const methods = [
    PaymentMethod(id: 1, name: 'cod', display_name: 'Cash', driver: 'cod'),
    PaymentMethod(
      id: 2,
      name: 'paymob',
      display_name: 'Card (Paymob)',
      driver: 'paymob',
    ),
  ];
  List<Override> checkout(CustomerCart cart, [ApplyOfferResult? offer]) => [
    cartProvider.overrideWith(() => _FakeCart(cart, offer)),
    governoratesProvider.overrideWith((ref) async => const [gov]),
    checkoutBranchesProvider.overrideWith((ref) async => branches),
    paymentMethodsProvider.overrideWith((ref) async => methods),
    installmentInfoProvider.overrideWith(
      (ref) async => InstallmentInfo.disabled,
    ),
    checkoutSlotsProvider.overrideWith((ref, key) async => ['10:00', '10:30']),
  ];
  String draft(Map<String, dynamic> d) => jsonEncode(d);

  group('totals math', () {
    test('fitting: per tyre at the branch, free for 4+, never on delivery', () {
      expect(fittingFee(branch: true, tyres: 2, feePerTyre: 5000), 10000);
      expect(fittingFee(branch: true, tyres: 3, feePerTyre: 5000), 15000);
      expect(fittingFee(branch: true, tyres: 4, feePerTyre: 5000), 0);
      expect(fittingFee(branch: true, tyres: 0, feePerTyre: 5000), 0);
      expect(fittingFee(branch: false, tyres: 2, feePerTyre: 5000), 0);
    });

    test('shipping and fitting are never charged together', () {
      num total({required bool branch, num? shipping, int tyres = 2}) =>
          checkoutTotal(
            subtotal: 125000,
            shipping: shipping,
            branch: branch,
            tyres: tyres,
            feePerTyre: 5000,
          );
      expect(total(branch: false, shipping: 5000), 130000);
      expect(total(branch: false), 125000); // no governorate yet
      expect(total(branch: true, shipping: 5000), 135000);
      expect(total(branch: true, tyres: 4), 125000);
    });

    test('the discount is the figure the API returned (tyres only)', () {
      // 2 tyres 125,000 + gauge 12,000: 5% of the tyres = 6,250, not of 137,000
      expect(
        checkoutTotal(
          subtotal: 137000,
          discount: 6250,
          shipping: 25000,
          branch: false,
          tyres: 2,
          feePerTyre: 5000,
        ),
        155750,
      );
      expect(
        checkoutTotal(
          subtotal: 1000,
          discount: 5000,
          branch: false,
          tyres: 0,
          feePerTyre: 0,
        ),
        0,
      );
    });

    test('branch slot is sent as Baghdad time', () {
      expect(baghdadIso('2026-12-20', '10:00'), '2026-12-20T10:00:00+03:00');
      expect(baghdadText('2026-12-20T07:00:00Z'), '2026-12-20 10:00');
      expect(dayFrom(DateTime(2026, 12, 31), 1), '2027-01-01');
    });
  });

  group('form validation', () {
    test('Iraqi phone as web helpers/phone.ts', () {
      for (final ok in [
        '07701234567',
        '7701234567',
        '+9647701234567',
        '009647701234567',
        '0770 123 4567',
      ]) {
        expect(isValidIraqiPhone(ok), isTrue, reason: ok);
      }
      for (final bad in ['', '0770123456', '06701234567', '077012345678']) {
        expect(isValidIraqiPhone(bad), isFalse, reason: bad);
      }
      expect(normalizeIraqiPhone('0770 123 4567'), '9647701234567');
    });

    test('delivery needs governorate + address, branch needs a slot', () {
      Map<String, String> errors({
        String phone = '07701234567',
        bool branch = false,
        int? gov = 1,
        String address = 'Karrada, street 1, house 1',
        String? time,
      }) => checkoutErrors(
        name: 'Ali',
        phone: phone,
        branch: branch,
        branchId: 1,
        governorateId: gov,
        address: address,
        time: time,
        validPhone: isValidIraqiPhone,
      );
      expect(errors(), isEmpty);
      expect(errors(phone: '12345'), {'phone': 'phone'});
      expect(errors(gov: null, address: 'short'), {
        'governorate': 'required',
        'address': 'address',
      });
      expect(errors(branch: true), {'time': 'slots'});
      expect(
        errors(branch: true, time: '10:00', gov: null, address: ''),
        isEmpty,
      );
    });
  });

  testWidgets('checkout: delivery adds shipping, branch adds fitting', (
    tester,
  ) async {
    // 1 line of 1 tyre at 100,000
    await _pump(
      tester,
      const CheckoutScreen(),
      rtl: false,
      height: 4000, // the whole page is built: the list is lazy
      overrides: checkout(_cart(lines: 1)),
      prefs: {
        'tm_checkout_draft': draft({'governorate_id': 1}),
      },
    );
    String total() => tester
        .widgetList<Text>(
          find.descendant(
            of: find.byKey(const Key('checkout-total')),
            matching: find.byType(Text),
          ),
        )
        .last
        .data!;
    expect(total(), '125,000 IQD');

    final container = ProviderScope.containerOf(
      tester.element(find.byType(CheckoutScreen)),
    );
    container.read(checkoutDraftProvider.notifier).patch({'type': 'basra'});
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(total(), '105,000 IQD');
    expect(tester.takeException(), isNull);
  });

  testWidgets('checkout: coupon discount and invalid form stay on the page', (
    tester,
  ) async {
    const offer = ApplyOfferResult(
      discount: 5000,
      subtotal: 100000,
      total: 95000,
      offer: AppliedOffer(code: 'MAX5', title: '5% off'),
    );
    await _pump(
      tester,
      const CheckoutScreen(),
      rtl: false,
      height: 4000,
      overrides: checkout(_cart(lines: 1), offer),
      prefs: {
        'tm_checkout_draft': draft({
          'governorate_id': 1,
          'customer_phone': '12345',
        }),
      },
    );
    expect(find.text('− 5,000 IQD'), findsOneWidget);
    expect(find.text('120,000 IQD'), findsWidgets); // 95,000 + 25,000 shipping
    final confirm = find.byKey(const Key('checkout-confirm'));
    await tester.scrollUntilVisible(
      confirm,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(confirm);
    await tester.pump();
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.byType(CheckoutScreen), findsOneWidget);
  });

  testWidgets('thank-you shows the next-order coupon from the raw JSON', (
    tester,
  ) async {
    orderJson[7] = {
      'next_order_coupon': {
        'code': 'TM-UK9G1Q',
        'discount_percent': 5,
        'expires_at': '2027-01-18T00:00:00+03:00',
      },
    };
    addTearDown(orderJson.clear);
    await _pump(
      tester,
      const OrderConfirmationScreen(orderId: 7),
      rtl: false,
      overrides: [orderDetailProvider(7).overrideWith((ref) async => _order())],
    );
    expect(find.textContaining('#ORD-12345', findRichText: true), findsWidgets);
    await tester.scrollUntilVisible(
      find.byKey(const Key('thanks-coupon')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('TM-UK9G1Q'), findsOneWidget);
    expect(find.textContaining('2027-01-18'), findsOneWidget);
  });

  for (final rtl in [false, true]) {
    final tag = rtl ? 'RTL' : 'LTR';

    testWidgets('Cart fits ($tag)', (tester) async {
      await _pump(
        tester,
        const CartScreen(),
        rtl: rtl,
        overrides: [cartProvider.overrideWith(() => _FakeCart(_cart()))],
      );
      expect(tester.takeException(), isNull);
      expect(find.text('−'), findsNWidgets(3));
      await tester.drag(find.byType(ListView).first, const Offset(0, -800));
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);
    });

    testWidgets('Cart empty state ($tag)', (tester) async {
      await _pump(
        tester,
        const CartScreen(),
        rtl: rtl,
        overrides: [
          cartProvider.overrideWith(
            () => _FakeCart(
              const CustomerCart(id: 1, subtotal: 0, items_count: 0),
            ),
          ),
        ],
      );
      expect(tester.takeException(), isNull);
      expect(find.text('−'), findsNothing);
    });

    for (final type in ['delivery', 'basra']) {
      testWidgets('Checkout $type fits ($tag)', (tester) async {
        await _pump(
          tester,
          const CheckoutScreen(),
          rtl: rtl,
          overrides: checkout(_cart()),
          prefs: {
            'tm_checkout_draft': draft({'type': type}),
          },
        );
        expect(tester.takeException(), isNull);
        for (var i = 0; i < 3; i++) {
          await tester.drag(find.byType(ListView).first, const Offset(0, -700));
          await tester.pump(const Duration(milliseconds: 500));
          expect(tester.takeException(), isNull);
        }
      });
    }

    testWidgets('Order confirmation fits ($tag)', (tester) async {
      await _pump(
        tester,
        const OrderConfirmationScreen(orderId: 7),
        rtl: rtl,
        overrides: [
          orderDetailProvider(7).overrideWith((ref) async => _order()),
        ],
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(TmButton).first, warnIfMissed: false);
      await tester.pump();
      await tester.drag(find.byType(ListView).first, const Offset(0, -1500));
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);
    });

    testWidgets('Track order fits ($tag)', (tester) async {
      await _pump(tester, const TrackOrderScreen(), rtl: rtl);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(TextField).first);
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  }
}
