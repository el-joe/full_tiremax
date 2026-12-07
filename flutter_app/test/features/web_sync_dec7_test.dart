import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_app/features/articles/data/articles_repository.dart';
import 'package:flutter_app/features/home/data/home_repository.dart';
import 'package:flutter_app/features/home/presentation/home_sections.dart';
import 'package:flutter_app/features/product/models/product.dart';
import 'package:flutter_app/features/product/presentation/product_detail_screen.dart';
import 'package:flutter_app/features/settings/data/public_settings_repository.dart';
import 'package:flutter_app/features/store/data/store_repository.dart';
import 'package:flutter_app/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

/// Covers the Flutter port of the 2026-12-06/07 web changes (FLUTTER_SYNC_PLAN.md).
void main() {
  test('installment estimate matches web calculator', () {
    final e = installmentEstimate(1000000, 30, 6);
    expect(e.down, 300000);
    expect(e.monthly, closeTo(116666.67, 0.01));
    expect(installmentEstimate(0, 30, 6).monthly, 0);
  });

  test('countdown shows days only when > 0 and never goes negative', () {
    final l = lookupAppLocalizations(const Locale('en'));
    expect(
      formatCountdown(
        const Duration(days: 1, hours: 4, minutes: 5, seconds: 9),
        l,
      ),
      '1d 04h 05m 09s',
    );
    expect(formatCountdown(const Duration(minutes: 3), l), '00h 03m 00s');
    expect(formatCountdown(const Duration(seconds: -5), l), '00h 00m 00s');
  });

  test('tire spec options keep numeric values, label falls back to value', () {
    final o = parseTireSpecOptions({
      'width': [
        {'value': '205', 'label': '205'},
        {'value': 'abc', 'label': 'bad'},
      ],
      'rim_diameter': [
        {'value': '16', 'label': null},
      ],
    });
    expect(o['width']!.map((e) => e.value), [205]);
    expect(o['rim_diameter']!.single.label, '16');
  });

  test('public settings: announcements, expert links, images', () {
    final s = PublicSettings.fromJson({
      'announcement_enabled': true,
      'announcement_text': 'Free fitting | 0% installments\nWinter sale',
      'expert_call_url': 'tel:+9647700000000',
      'card_banner_1': 'https://x/b1.png',
      'card_banner_2': null,
    });
    expect(s.announcements, ['Free fitting', '0% installments', 'Winter sale']);
    expect(s.showExpert, isTrue);
    expect(s.images, {'card_banner_1': 'https://x/b1.png'});
    expect(
      PublicSettings.fromJson({
        'announcement_enabled': false,
        'announcement_text': 'hidden',
      }).announcements,
      isEmpty,
    );
  });

  test('site reviews and articles parse API rows', () {
    final r = SiteReviews.fromJson({
      'average': 4.6,
      'count': 12,
      'items': [
        {'id': 1, 'rating': 9, 'comment': 'Great', 'name': null},
      ],
    });
    expect(r.items.single.rating, 5);
    final a = Article.fromJson({
      'id': 3,
      'slug': 'tire-care',
      'title': 'Tire care',
      'excerpt': ' ',
      'cover': null,
      'video_url': 'https://youtu.be/abcdefghijk',
      'published_at': '2026-12-06T10:00:00+00:00',
    });
    expect(a.excerpt, isNull);
    expect(a.videoUrl, isNotNull);
    expect(a.publishedAt!.year, 2026);
  });

  test('store query sends origin and production year', () {
    final q = const ProductFilters(
      origin: 'Japan',
      productionYear: 2025,
    ).toQuery(1);
    expect(q['origin'], 'Japan');
    expect(q['production_year'], 2025);
    final cleared = const ProductFilters(origin: 'Japan')
        .copyWith(clearOrigin: true);
    expect(cleared.toQuery(1).containsKey('origin'), isFalse);
  });

  testWidgets('quantity sheet stops at stock and returns the picked quantity', (
    tester,
  ) async {
    final json = jsonDecode(
      File('test/fixtures/products.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final product = Product.fromJson(
      (json['data'] as List).first as Map<String, dynamic>,
    ).copyWith(stock: 2, effective_price: 100);
    int? picked;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => picked = await showQuantitySheet(
              context,
              product: product,
              confirmLabel: 'OK',
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byTooltip('+'));
      await tester.pump();
    }
    expect(find.text('2'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(picked, 2);
  });
}
