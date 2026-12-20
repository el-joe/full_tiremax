import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/branch.dart';
import '../../../core/models/governorate.dart';
import '../../../core/network/api_client.dart';
import '../../orders/models/order.dart';
import '../models/payment.dart';
import '../models/payment_method.dart';

/// Handles the checkout-time endpoints: governorates, branches, payment
/// gateways, order creation and payment lookup. Mirrors
/// `frontend/components/pages/checkout/CheckoutForm.tsx`.
///
/// Note: unlike the task brief assumed, the real checkout flow does NOT use
/// the saved `/addresses` CRUD endpoints at all — `createOrderSchemas.ts` and
/// the Postman `POST /orders` body take a freeform `shipping_address` string
/// plus `governorate_id` directly (or `branch_id` for branch pickup), with
/// no `address_id` field anywhere. So this repository intentionally has no
/// address methods; checkout collects the address inline.
/// Global installment settings + bank account for down-payment transfers
/// (from `GET payment-gateways`, mirrors web `InstallmentSection`).
class InstallmentInfo {
  const InstallmentInfo({
    required this.enabled,
    required this.minDownPercent,
    required this.months,
    this.bank = const {},
  });

  final bool enabled;
  final int minDownPercent;
  final List<int> months;
  final Map<String, String> bank;

  static const disabled = InstallmentInfo(
    enabled: false,
    minDownPercent: 30,
    months: [],
  );
}

class CheckoutRepository {
  CheckoutRepository(this._dio);

  final Dio _dio;

  Future<List<Governorate>> fetchGovernorates() async {
    final response = await _dio.get('governorates');
    final data =
        (response.data as Map<String, dynamic>)['data'] as List<dynamic>;
    return data
        .map((e) => Governorate.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Branch>> fetchBranches() async {
    final response = await _dio.get('branches');
    final data =
        (response.data as Map<String, dynamic>)['data'] as List<dynamic>;
    return data.map((e) => Branch.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<PaymentMethod>> fetchPaymentMethods() async {
    final response = await _dio.get('payment-gateways');
    final data =
        (response.data as Map<String, dynamic>)['data'] as List<dynamic>;
    return data
        .map((e) => PaymentMethod.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<InstallmentInfo> fetchInstallmentInfo() async {
    final res =
        (await _dio.get('payment-gateways')).data as Map<String, dynamic>;
    final inst = res['installments'];
    final gateways = (res['data'] as List).cast<Map<String, dynamic>>();
    final bankGw = gateways.where((g) => g['driver'] == 'bank_transfer');
    if (inst is! Map || bankGw.isEmpty) return InstallmentInfo.disabled;
    final bank = <String, String>{
      for (final e in ((bankGw.first['bank_details'] as Map?) ?? {}).entries)
        if (e.value != null && '${e.value}'.isNotEmpty)
          '${e.key}': '${e.value}',
    };
    return InstallmentInfo(
      enabled: inst['enabled'] == true,
      minDownPercent: (inst['min_down_percent'] as num?)?.toInt() ?? 30,
      months: [
        for (final m in (inst['months'] as List? ?? [])) (m as num).toInt(),
      ],
      bank: bank,
    );
  }

  Future<Order> createOrder({
    required String type,
    required String paymentMethod,
    String? customerName,
    String? customerPhone,
    String? customerEmail,
    String? locale,
    String? offerCode,
    String? notes,
    int? governorateId,
    String? shippingAddress,
    int? branchId,
    String? bookingAt,
    num? downPayment,
    int? installmentMonths,
    String? proofPath,
  }) async {
    final body = <String, dynamic>{
      'type': type,
      'payment_method': paymentMethod,
      if (customerName != null && customerName.isNotEmpty)
        'customer_name': customerName,
      if (customerPhone != null && customerPhone.isNotEmpty)
        'customer_phone': customerPhone,
      if (customerEmail != null && customerEmail.isNotEmpty)
        'customer_email': customerEmail,
      'locale': ?locale,
      if (offerCode != null && offerCode.isNotEmpty) 'offer_code': offerCode,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
      if (type == 'basra' && branchId != null) 'branch_id': branchId,
      if (type == 'basra' && bookingAt != null) 'booking_at': bookingAt,
      if (type != 'basra' && governorateId != null)
        'governorate_id': governorateId,
      if (type != 'basra' && shippingAddress != null)
        'shipping_address': shippingAddress,
    };
    if (paymentMethod == 'installment') {
      body['down_payment'] = downPayment;
      body['installment_months'] = installmentMonths;
    }
    final response = await _dio.post(
      'orders',
      data: paymentMethod == 'installment' && proofPath != null
          ? FormData.fromMap({
              ...body,
              'payment_proof': await MultipartFile.fromFile(proofPath),
            })
          : body,
    );
    final res = response.data as Map<String, dynamic>;
    return Order.fromJson(res['data'] as Map<String, dynamic>);
  }

  /// Books a branch service at the visit of [orderId] (web checkout add-on,
  /// `POST bookings` with `order_id`); returns the booking id.
  Future<int> bookService({
    required int branchId,
    required int serviceId,
    required int orderId,
    required String scheduledAt,
    required String customerName,
    required String customerPhone,
    String? locale,
  }) async {
    final res = await _dio.post(
      'bookings',
      data: {
        'branch_id': branchId,
        'service_id': serviceId,
        'order_id': orderId,
        'scheduled_at': scheduledAt,
        'customer_name': customerName,
        'customer_phone': customerPhone,
        'locale': ?locale,
      },
    );
    return (((res.data as Map)['data'] as Map)['id'] as num).toInt();
  }

  /// Returns null if the order has no payment record yet (e.g. COD), mirroring
  /// the web's try/catch-and-proceed behavior.
  Future<Payment?> fetchPayment(int orderId) async {
    try {
      final response = await _dio.get('orders/$orderId/payment');
      final body = response.data as Map<String, dynamic>;
      final data = Map<String, dynamic>.from(body['data'] as Map);
      // Laravel serialises decimals as strings ("49000.00").
      final amount = data['amount'];
      if (amount is String) data['amount'] = num.tryParse(amount) ?? 0;
      return Payment.fromJson(data);
    } catch (_) {
      // COD / missing / unparseable payment record: proceed to confirmation.
      return null;
    }
  }
}

final checkoutRepositoryProvider = Provider<CheckoutRepository>((ref) {
  return CheckoutRepository(ref.watch(apiClientProvider));
});

final governoratesProvider = FutureProvider<List<Governorate>>((ref) {
  return ref.watch(checkoutRepositoryProvider).fetchGovernorates();
});

final checkoutBranchesProvider = FutureProvider<List<Branch>>((ref) {
  return ref.watch(checkoutRepositoryProvider).fetchBranches();
});

final paymentMethodsProvider = FutureProvider<List<PaymentMethod>>((ref) {
  return ref.watch(checkoutRepositoryProvider).fetchPaymentMethods();
});

final installmentInfoProvider = FutureProvider<InstallmentInfo>((ref) {
  return ref.watch(checkoutRepositoryProvider).fetchInstallmentInfo();
});
