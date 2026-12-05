// Basic smoke test for the TireMax app scaffolding.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_app/core/providers/locale_provider.dart';
import 'package:flutter_app/main.dart';

/// Boots the app past the animated splash (onboarding already completed).
Future<void> _boot(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({'onboarding_done': true});
  await tester.pumpWidget(const ProviderScope(child: TireMaxApp()));
  await tester.pump(const Duration(seconds: 3));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('App renders home placeholder', (WidgetTester tester) async {
    await _boot(tester);

    // Arabic is the default language.
    expect(find.text('الرئيسية'), findsWidgets);
  });

  testWidgets('Defaults to RTL Arabic and switching to English flips to LTR', (
    WidgetTester tester,
  ) async {
    await _boot(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(TireMaxApp)),
    );
    final context = tester.element(find.byType(Scaffold).first);
    expect(Directionality.of(context), TextDirection.rtl);
    await container.read(localeProvider.notifier).setLocale(const Locale('en'));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsWidgets);
    expect(find.text('الرئيسية'), findsNothing);
  });
}

