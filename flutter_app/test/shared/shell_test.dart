import 'package:flutter/material.dart';
import 'package:flutter_app/core/router/app_router.dart';
import 'package:flutter_app/features/cart/models/customer_cart.dart';
import 'package:flutter_app/features/cart/providers/cart_provider.dart';
import 'package:flutter_app/features/notifications/providers/notifications_provider.dart';
import 'package:flutter_app/features/settings/data/public_settings_repository.dart';
import 'package:flutter_app/features/store/data/store_repository.dart';
import 'package:flutter_app/l10n/app_localizations.dart';
import 'package:flutter_app/shared/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeCart extends CartNotifier {
  @override
  Future<CustomerCart> build() async =>
      const CustomerCart(id: 1, subtotal: 0, items_count: 3);
}

Future<void> _pump(
  WidgetTester tester, {
  Map<String, Object> prefs = const {},
}) {
  SharedPreferences.setMockInitialValues(prefs);
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [
      ShellRoute(
        builder: (_, _, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => Scaffold(
              appBar: const TmAppBar(home: true),
              body: ListView(
                children: [
                  SectionHeader(title: 'إطارات', actionLabel: 'عرض الكل'),
                  for (final s in TmButtonStyle.values)
                    TmButton(label: 'زر', style: s, onPressed: () {}),
                ],
              ),
            ),
          ),
          GoRoute(
            path: '/store',
            builder: (_, _) => const AppScaffold(title: 'المتجر'),
          ),
        ],
      ),
    ],
  );
  return tester.pumpWidget(
    ProviderScope(
      overrides: [
        cartProvider.overrideWith(_FakeCart.new),
        unreadCountProvider.overrideWith((_) async => 2),
        publicSettingsProvider.overrideWith(
          (_) async => const PublicSettings(
            whatsappButtonEnabled: true,
            whatsappNumber: '9647700000000',
          ),
        ),
        vehicleMakesProvider.overrideWith((_) async => const <VehicleOption>[]),
        tyreSizesProvider.overrideWith((_) async => const ['205/55 R16']),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child!,
        ),
      ),
    ),
  );
}

void main() {
  test('flows hide the tab bar', () {
    for (final p in ['/', '/store', '/cart', '/profile', '/favorites']) {
      expect(BottomNavBar.showsOn(p), isTrue, reason: p);
    }
    for (final p in ['/product/3', '/checkout', '/reservation']) {
      expect(BottomNavBar.showsOn(p), isFalse, reason: p);
    }
  });

  testWidgets('home chrome: five tabs, my car pill, help button (RTL)', (
    tester,
  ) async {
    await _pump(tester);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    for (final t in ['الرئيسية', 'المتجر', 'الخدمات', 'السلة', 'حسابي']) {
      expect(find.text(t), findsOneWidget);
    }
    expect(find.text('3'), findsOneWidget); // cart badge
    expect(find.text('2'), findsOneWidget); // unread notifications

    // no saved car: the pill opens the vehicle form
    await tester.tap(find.text('سيارتي'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('احفظ وابحث'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('إغلاق'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('تحتاج مساعدة؟'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      find.text('هلا تاير ماكس، أريد مساعدة باختيار التاير المناسب'),
      findsOneWidget,
    );
    expect(find.text('فتح واتساب'), findsOneWidget);
  });

  testWidgets('saved car: sheet shows it and the help message mentions it', (
    tester,
  ) async {
    await _pump(
      tester,
      prefs: {
        'tm_car': '{"make":"تويوتا","model":"كورولا","year":"2022","size":"205/55 R16"}',
      },
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('سيارتي'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('تويوتا كورولا 2022'), findsOneWidget);
    expect(find.text('205/55 R16'), findsOneWidget);

    await tester.tap(find.text('حذف'));
    await tester.pumpAndSettle();
    expect(find.text('حذفنا سيارتك'), findsOneWidget);
    expect((await SharedPreferences.getInstance()).getString('tm_car'), isNull);
  });

  testWidgets('inner screens get back-less title bar on tab roots', (
    tester,
  ) async {
    await _pump(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('المتجر'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(AppBackButton), findsNothing);
    expect(find.text('المتجر'), findsNWidgets(2)); // title + active tab
  });
}
