import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/network/api_client.dart';
import '../../auth/providers/auth_provider.dart';
import '../../product/models/product.dart';
import '../data/favorites_repository.dart';

const _guestKey = 'tm_fav'; // same key as the web's localStorage

/// Favourite product ids: the account's list (`GET /favorites`) when signed
/// in, otherwise kept on this device like the web (`useFav.ts`).
class FavoritesNotifier extends Notifier<Set<int>> {
  bool _guest = false;
  bool _dirty = false;

  /// Completes once the first ids were read (device or server).
  Future<void> ready = Future.value();

  @override
  Set<int> build() {
    _guest = !ref.watch(isLoggedInProvider);
    _dirty = false;
    ready = _guest ? _loadGuest() : _loadServer();
    return <int>{};
  }

  Future<void> _loadGuest() async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_guestKey);
      // a heart tapped before the read finished wins
      if (raw != null && !_dirty && ref.mounted) {
        state = {for (final e in jsonDecode(raw) as List) (e as num).toInt()};
      }
    } catch (_) {
      // unreadable storage = no favourites
    }
  }

  Future<void> _loadServer() async {
    try {
      final favorites = await ref
          .read(favoritesRepositoryProvider)
          .fetchFavorites();
      if (!_dirty && ref.mounted) state = favorites.map((f) => f.id).toSet();
    } catch (_) {
      // Leave state empty; a toggle still round-trips to the real API.
    }
  }

  /// Replaces the id set wholesale, e.g. after the server list was loaded.
  void syncIds(Iterable<int> ids) => state = ids.toSet();

  Future<void> toggle(int productId) async {
    final wasFavorited = state.contains(productId);
    _dirty = true;
    state = wasFavorited
        ? ({...state}..remove(productId))
        : ({...state}..add(productId));
    if (_guest) {
      (await SharedPreferences.getInstance()).setString(
        _guestKey,
        jsonEncode(state.toList()),
      );
      return;
    }

    final repository = ref.read(favoritesRepositoryProvider);
    try {
      await repository.toggle(productId);
    } catch (_) {
      // Roll back optimistic update on failure.
      state = wasFavorited
          ? ({...state}..add(productId))
          : ({...state}..remove(productId));
      rethrow;
    }
  }
}

final favoritesProvider = NotifierProvider<FavoritesNotifier, Set<int>>(
  FavoritesNotifier.new,
);

/// The favourite products as full catalogue cards, in the order they were
/// saved (web `FavGrid`: ids → `GET products?ids[]`).
final favoriteProductsProvider = FutureProvider<List<Product>>((ref) async {
  await ref.watch(favoritesProvider.notifier).ready;
  final ids = ref.watch(favoritesProvider).toList();
  final dio = ref.watch(apiClientProvider);
  // the API answers 4 ids per request
  final pages = await Future.wait([
    for (var i = 0; i < ids.length; i += 4)
      dio.get(
        'products',
        queryParameters: {'ids[]': ids.skip(i).take(4).toList()},
      ),
  ]);
  final list = [
    for (final res in pages)
      for (final e in (res.data as Map<String, dynamic>)['data'] as List)
        Product.fromJson(e as Map<String, dynamic>),
  ];
  return [for (final id in ids) ...list.where((p) => p.id == id)];
});
