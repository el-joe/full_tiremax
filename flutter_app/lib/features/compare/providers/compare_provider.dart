import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/network/api_client.dart';
import '../../product/models/product.dart';

const maxCompare = 3; // web MAX_COMPARE
const _key = 'tiremax_compare';

/// Ids of products chosen for comparison, persisted locally (mirrors the web
/// `useCompare` hook / `tiremax_compare` localStorage key).
class CompareNotifier extends Notifier<List<int>> {
  @override
  List<int> build() {
    SharedPreferences.getInstance().then((p) {
      final saved = (p.getStringList(_key) ?? [])
          .map(int.tryParse)
          .whereType<int>()
          .toList();
      if (saved.isNotEmpty && state.isEmpty) state = saved;
    });
    return const [];
  }

  Future<void> _save() async => (await SharedPreferences.getInstance())
      .setStringList(_key, state.map((e) => '$e').toList());

  /// Returns false when the list is full and [id] was not added.
  bool toggle(int id) {
    if (state.contains(id)) {
      state = state.where((e) => e != id).toList();
    } else if (state.length >= maxCompare) {
      return false;
    } else {
      state = [...state, id];
    }
    _save();
    return true;
  }

  void remove(int id) {
    state = state.where((e) => e != id).toList();
    _save();
  }

  void clear() {
    state = const [];
    _save();
  }
}

final compareProvider = NotifierProvider<CompareNotifier, List<int>>(
  CompareNotifier.new,
);

/// Products for the current compare ids, in the order they were added.
final compareProductsProvider = FutureProvider<List<Product>>((ref) async {
  final ids = ref.watch(compareProvider);
  if (ids.isEmpty) return const [];
  final res = await ref
      .watch(apiClientProvider)
      .get('products', queryParameters: {'ids[]': ids});
  final list = ((res.data as Map<String, dynamic>)['data'] as List)
      .map((e) => Product.fromJson(e as Map<String, dynamic>))
      .toList();
  return [for (final id in ids) ...list.where((p) => p.id == id)];
});
