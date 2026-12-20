import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../models/apply_offer_result.dart';
import '../models/customer_cart.dart';

/// Handles the `cart` endpoints. Mirrors `frontend/hooks/useCart.ts`.
class CartRepository {
  CartRepository(this._dio);

  final Dio _dio;

  Future<CustomerCart> fetchCart() async {
    final response = await _dio.get('cart');
    final body = response.data as Map<String, dynamic>;
    return _cart(body['data']);
  }

  Future<CustomerCart> addItem({
    required int productId,
    required int quantity,
  }) async {
    final response = await _dio.post(
      'cart/items',
      data: {'product_id': productId, 'quantity': quantity},
    );
    final body = response.data as Map<String, dynamic>;
    return _cart(body['data']);
  }

  Future<CustomerCart> updateItem({
    required int itemId,
    required int quantity,
  }) async {
    final response = await _dio.put(
      'cart/items/$itemId',
      data: {'quantity': quantity},
    );
    final body = response.data as Map<String, dynamic>;
    return _cart(body['data']);
  }

  Future<CustomerCart> removeItem(int itemId) async {
    final response = await _dio.delete('cart/items/$itemId');
    final body = response.data as Map<String, dynamic>;
    return _cart(body['data']);
  }

  /// `DELETE cart` replies with `data: null`, so there is no cart to parse.
  Future<void> clearCart() async {
    await _dio.delete('cart');
  }

  /// WhatsApp cart-reminder link: bring that cart's items back on this device
  /// (web `CartPanel`, `POST cart/restore`).
  Future<void> restoreCart({required int cartId, required String token}) =>
      _dio.post('cart/restore', data: {'cart_id': cartId, 'token': token});

  /// Cart-reminder consent (web `ReminderOpt`, `PUT cart/reminder`).
  Future<void> setReminder({
    required bool consent,
    String? phone,
    String? locale,
  }) => _dio.put(
    'cart/reminder',
    data: {
      'consent': consent,
      if (phone != null && phone.isNotEmpty) 'phone': phone,
      'locale': ?locale,
    },
  );

  Future<ApplyOfferResult> applyOffer(String code, {int? governorateId}) async {
    final response = await _dio.post(
      'cart/apply-offer',
      data: {'code': code, 'governorate_id': ?governorateId},
    );
    final body = response.data as Map<String, dynamic>;
    return ApplyOfferResult.fromJson(body['data'] as Map<String, dynamic>);
  }
}

/// Size line of each cart product ("205/55 R16" / battery code) by product id.
/// Read from the raw JSON: the freezed `CartProduct` has no spec fields.
final cartProductSizes = <int, String>{};

CustomerCart _cart(Object? data) {
  final json = data as Map<String, dynamic>;
  for (final i in (json['items'] as List? ?? const [])) {
    final p = (i as Map)['product'];
    if (p is! Map) continue;
    final size =
        (p['tire_spec'] as Map?)?['size_string'] ??
        (p['battery_spec'] as Map?)?['size_code'];
    if (size != null) cartProductSizes[(p['id'] as num).toInt()] = '$size';
  }
  return CustomerCart.fromJson(json);
}

final cartRepositoryProvider = Provider<CartRepository>((ref) {
  return CartRepository(ref.watch(apiClientProvider));
});
