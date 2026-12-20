import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/providers/auth_provider.dart';
import '../../features/cart/providers/cart_provider.dart';
import '../../features/product/models/product.dart';
import '../network/api_client.dart';

/// Device-only state of the redesign, kept in `shared_preferences` under the
/// same keys the website uses in localStorage (web `TmProvider`, `Recent`,
/// `ProductAlert`). Values load asynchronously: providers start empty and
/// update once read, so always `ref.watch` them.
abstract class PrefNotifier<T> extends Notifier<T> {
  PrefNotifier(this.key, this.empty);

  final String key;
  final T empty;
  bool _dirty = false;

  T decode(Object? json);
  Object? encode(T value) => value;

  @override
  T build() {
    _dirty = false;
    _load();
    return empty;
  }

  Future<void> _load() async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(key);
      // a value set before the read finished wins
      if (raw != null && !_dirty && ref.mounted) {
        state = decode(jsonDecode(raw));
      }
    } catch (_) {
      // unreadable or missing storage = empty
    }
  }

  void set(T value) {
    _dirty = true;
    state = value;
    SharedPreferences.getInstance()
        .then(
          (p) => value == empty
              ? p.remove(key)
              : p.setString(key, jsonEncode(encode(value))),
        )
        .catchError((Object _) => false);
  }
}

// ── My car (web `tm_car`) ──

class TmCar {
  const TmCar({
    required this.make,
    required this.model,
    required this.year,
    required this.size,
  });

  factory TmCar.fromJson(Map<String, dynamic> j) => TmCar(
    make: '${j['make'] ?? ''}',
    model: '${j['model'] ?? ''}',
    year: '${j['year'] ?? ''}',
    size: '${j['size'] ?? ''}',
  );

  final String make;
  final String model;
  final String year;

  /// Tyre size the customer confirmed, e.g. `205/55 R16` (always LTR).
  final String size;

  String get label => '$make $model $year';

  Map<String, dynamic> toJson() => {
    'make': make,
    'model': model,
    'year': year,
    'size': size,
  };
}

class MyCarNotifier extends PrefNotifier<TmCar?> {
  MyCarNotifier() : super('tm_car', null);
  @override
  TmCar? decode(Object? json) =>
      json is Map<String, dynamic> ? TmCar.fromJson(json) : null;
  @override
  Object? encode(TmCar? value) => value?.toJson();
}

final myCarProvider = NotifierProvider<MyCarNotifier, TmCar?>(
  MyCarNotifier.new,
);

// ── Activated coupon (web `tm_coupon`) ──

class CouponNotifier extends PrefNotifier<String?> {
  CouponNotifier() : super('tm_coupon', null);
  @override
  String? decode(Object? json) =>
      json is String && json.isNotEmpty ? json : null;
}

/// Coupon code the customer activated; [couponSyncProvider] re-applies it.
final couponProvider = NotifierProvider<CouponNotifier, String?>(
  CouponNotifier.new,
);

/// The API forgets the coupon whenever the cart changes: put it back quietly
/// (web `TmProvider` effect). Watched once by `AppShell`.
final couponSyncProvider = Provider<void>((ref) {
  String? tried;
  void sync() {
    final coupon = ref.read(couponProvider);
    final cart = ref.read(cartProvider).value;
    final notifier = ref.read(cartProvider.notifier);
    if (coupon == null ||
        cart == null ||
        cart.items_count == 0 ||
        notifier.appliedOffer != null) {
      return;
    }
    // one attempt per cart content, so a rejected code is not retried forever
    final signature = '$coupon|${cart.items_count}|${cart.subtotal}';
    if (signature == tried) return;
    tried = signature;
    notifier.applyOffer(coupon);
  }

  ref.listen(couponProvider, (_, _) => sync());
  ref.listen(cartProvider, (_, _) => sync(), fireImmediately: true);
});

// ── Welcome bar (web `tm_welcome_hidden`) ──

class _BoolPref extends PrefNotifier<bool> {
  _BoolPref(String key) : super(key, false);
  @override
  bool decode(Object? json) => json == true;
}

/// True once the customer closed the first-order bar.
final welcomeHiddenProvider = NotifierProvider<PrefNotifier<bool>, bool>(
  () => _BoolPref('tm_welcome_hidden'),
);

class WelcomeOffer {
  const WelcomeOffer({
    required this.code,
    required this.title,
    required this.discountPercent,
    required this.eligible,
  });

  factory WelcomeOffer.fromJson(Map<String, dynamic> j) => WelcomeOffer(
    code: '${j['code'] ?? ''}',
    title: '${j['title'] ?? ''}',
    discountPercent: num.tryParse('${j['discount_percent']}') ?? 0,
    eligible: j['eligible'] == true,
  );

  final String code;
  final String title;
  final num discountPercent;
  final bool eligible;
}

/// `GET offers/welcome`: the first-order offer, or null when there is none.
/// Refetched when the customer signs in or out.
final welcomeOfferProvider = FutureProvider<WelcomeOffer?>((ref) async {
  ref.watch(isLoggedInProvider);
  try {
    final res = await ref.watch(apiClientProvider).get('offers/welcome');
    final data = res.data is Map ? (res.data as Map)['data'] : null;
    return data is Map<String, dynamic> && '${data['code'] ?? ''}'.isNotEmpty
        ? WelcomeOffer.fromJson(data)
        : null;
  } on DioException {
    return null;
  }
});

// ── Recently viewed (web `tm_seen`, last 5) ──

/// Tyre size or battery size code (web `sizeOf`); always rendered LTR.
String productSize(Product p) {
  final tyre = p.tire_spec?.size_string ?? '';
  return tyre.isNotEmpty ? tyre : p.battery_spec?.size_code ?? '';
}

/// First usable image URL of a product (web `imageOf`), or null.
String? productImage(Product p) => (p.primary_image ?? '').isNotEmpty
    ? p.primary_image
    : (p.images.isNotEmpty ? p.images.first.url : null);

class SeenProduct {
  const SeenProduct({
    required this.id,
    required this.name,
    required this.size,
    required this.image,
  });

  factory SeenProduct.of(Product p) => SeenProduct(
    id: p.id,
    name: p.name,
    size: productSize(p),
    image: productImage(p) ?? '',
  );

  factory SeenProduct.fromJson(Map<String, dynamic> j) => SeenProduct(
    id: (j['id'] as num).toInt(),
    name: '${j['name'] ?? ''}',
    size: '${j['size'] ?? ''}',
    image: '${j['image'] ?? ''}',
  );

  final int id;
  final String name;
  final String size;
  final String image;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'size': size,
    'image': image,
  };
}

class RecentlyViewedNotifier extends PrefNotifier<List<SeenProduct>> {
  RecentlyViewedNotifier() : super('tm_seen', const []);
  @override
  List<SeenProduct> decode(Object? json) => [
    for (final e in json as List)
      SeenProduct.fromJson(e as Map<String, dynamic>),
  ];
  @override
  Object? encode(List<SeenProduct> value) => [
    for (final p in value) p.toJson(),
  ];

  /// Call from the product page: newest first, no duplicates, 5 at most.
  void add(SeenProduct p) =>
      set([p, ...state.where((e) => e.id != p.id)].take(5).toList());
}

final recentlyViewedProvider =
    NotifierProvider<RecentlyViewedNotifier, List<SeenProduct>>(
      RecentlyViewedNotifier.new,
    );

// ── Stock / price alerts (web `tm_alerts`, keyed by product id) ──

class SavedAlert {
  const SavedAlert({
    this.id,
    required this.kind,
    required this.name,
    required this.size,
    required this.image,
  });

  factory SavedAlert.fromJson(Map<String, dynamic> j) => SavedAlert(
    id: (j['id'] as num?)?.toInt(),
    kind: '${j['kind'] ?? 'stock'}',
    name: '${j['name'] ?? ''}',
    size: '${j['size'] ?? ''}',
    image: '${j['image'] ?? ''}',
  );

  /// Server id of the alert (needed to cancel it).
  final int? id;

  /// `stock` | `price`.
  final String kind;
  final String name;
  final String size;
  final String image;

  Map<String, dynamic> toJson() => {
    'id': ?id,
    'kind': kind,
    'name': name,
    'size': size,
    'image': image,
  };
}

class AlertsNotifier extends PrefNotifier<Map<int, SavedAlert>> {
  AlertsNotifier() : super('tm_alerts', const {});
  @override
  Map<int, SavedAlert> decode(Object? json) => {
    for (final e in (json as Map<String, dynamic>).entries)
      int.parse(e.key): SavedAlert.fromJson(e.value as Map<String, dynamic>),
  };
  @override
  Object? encode(Map<int, SavedAlert> value) => {
    for (final e in value.entries) '${e.key}': e.value.toJson(),
  };

  void put(int productId, SavedAlert alert) =>
      set({...state, productId: alert});
  void remove(int productId) => set({...state}..remove(productId));
}

final alertsProvider = NotifierProvider<AlertsNotifier, Map<int, SavedAlert>>(
  AlertsNotifier.new,
);
