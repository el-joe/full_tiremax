import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/models/branch.dart';
import '../../../core/models/governorate.dart';

part 'order.freezed.dart';
part 'order.g.dart';

/// Mirrors `frontend/types/order.type.ts` (`IOrder`).
@freezed
abstract class Order with _$Order {
  const factory Order({
    required int id,
    required String reference,
    required String type, // "delivery" | "basra"
    required String status,
    required String payment_method,
    required String payment_status,
    required num subtotal,
    required num discount,
    required num shipping_fee,
    required num installation_fee,
    required num total,
    required String customer_name,
    required String customer_phone,
    String? customer_email,
    String? shipping_address,
    String? tracking_number,
    String? shipping_company,
    required String placed_at,
    @Default(false) bool is_guest,
    Governorate? governorate,
    Branch? branch,
    @Default(<OrderItem>[]) List<OrderItem> items,
    num? down_payment,
    int? installment_months,
    num? installment_amount,
    String? payment_proof_url,
    Map<String, String?>? bank_details, // transfer orders until they are paid
  }) = _Order;

  factory Order.fromJson(Map<String, dynamic> json) => _$OrderFromJson(json);
}

/// Mirrors `Item` nested in `order.type.ts`.
@freezed
abstract class OrderItem with _$OrderItem {
  const factory OrderItem({
    required int id,
    @Default(0) int product_id,
    required String product_name,
    @Default('') String product_sku,
    required int quantity,
    required num unit_price,
    required num total,
    String? image,
  }) = _OrderItem;

  factory OrderItem.fromJson(Map<String, dynamic> json) =>
      _$OrderItemFromJson(json);
}
