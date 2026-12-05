import 'package:flutter_app/features/compare/providers/compare_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('compare list toggles and caps at $maxCompare', () {
    SharedPreferences.setMockInitialValues({});
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final n = c.read(compareProvider.notifier);
    for (var i = 1; i <= maxCompare; i++) {
      expect(n.toggle(i), isTrue);
    }
    expect(n.toggle(99), isFalse);
    expect(c.read(compareProvider), [1, 2, 3, 4]);
    expect(n.toggle(2), isTrue);
    expect(c.read(compareProvider), [1, 3, 4]);
  });
}
