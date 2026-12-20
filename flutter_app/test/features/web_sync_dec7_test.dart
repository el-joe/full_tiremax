import 'package:flutter_app/features/articles/data/articles_repository.dart';
import 'package:flutter_app/features/home/data/home_repository.dart';
import 'package:flutter_app/features/settings/data/public_settings_repository.dart';
import 'package:flutter_app/features/store/data/store_repository.dart';
import 'package:flutter_test/flutter_test.dart';

/// Covers the Flutter port of the 2026-12-06/07 web changes (FLUTTER_SYNC_PLAN.md).
void main() {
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
}
