import 'package:flutter_app/core/models/branch.dart';
import 'package:flutter_app/features/articles/presentation/articles_screen.dart';
import 'package:flutter_app/features/services/data/services_repository.dart';
import 'package:flutter_app/features/services/models/service.dart';
import 'package:flutter_app/features/services/presentation/tm_page_bits.dart';
import 'package:flutter_test/flutter_test.dart';

Service _s(String slug, String name) =>
    Service(id: 1, slug: slug, name: name, duration_minutes: 30, price: 5000);

void main() {
  test('service tabs come from slug / name keywords (web lib.ts)', () {
    expect(serviceGroupOf(_s('tire-installation', 'تركيب الإطارات')), 'tires');
    expect(serviceGroupOf(_s('battery-replacement', 'x')), 'batteries');
    // a battery test is an inspection, not a battery job
    expect(serviceGroupOf(_s('battery-test', 'x')), 'check');
    expect(serviceGroupOf(_s('oil-change', 'تبديل دهن')), isNull);
  });

  test('ServiceDetail reads long description, video and FAQs', () {
    final d = ServiceDetail.fromJson({
      'id': 1,
      'slug': 'a',
      'name': 'A',
      'duration_minutes': 15,
      'price': 15000,
      'long_description': 'long',
      'video': {'url': 'https://x/v.mp4', 'poster': null},
      'faqs': [
        {'question': 'q', 'answer': 'a'},
      ],
    });
    expect(d.longDescription, 'long');
    expect(d.videoUrl, 'https://x/v.mp4');
    expect(d.videoPoster, isNull);
    expect(d.faqs.single.question, 'q');
    final bare = ServiceDetail.fromJson({
      'id': 1,
      'slug': 'a',
      'name': 'A',
      'duration_minutes': 15,
      'price': 1,
      'video': null,
    });
    expect(bare.videoUrl, isNull);
    expect(bare.faqs, isEmpty);
  });

  test('article body splits on "## " headings', () {
    expect(articleSections('intro\n## One\ntext 1\n## Two\ntext 2'), [
      ('', 'intro'),
      ('One', 'text 1'),
      ('Two', 'text 2'),
    ]);
    expect(articleSections(''), isEmpty);
    expect(articleSections('## Only\nbody'), [('Only', 'body')]);
  });

  test("today's hours follow the Baghdad weekday", () {
    const b = Branch(
      id: 1,
      code: 'B',
      name: 'B',
      is_main: true,
      is_active: true,
      schedules: [
        // Friday closed, Saturday open
        Schedule(day_of_week: 5, capacity: 1, is_closed: true),
        Schedule(
          day_of_week: 6,
          opens_at: '09:00:00',
          closes_at: '18:00:00',
          capacity: 1,
          is_closed: false,
        ),
      ],
    );
    // Fri 2026-12-18 22:00 UTC is already Saturday 01:00 in Baghdad
    expect(todayHours(b, now: DateTime.utc(2026, 12, 18, 22)), (
      '09:00',
      '18:00',
    ));
    expect(todayHours(b, now: DateTime.utc(2026, 12, 18, 12)), isNull);
  });
}
