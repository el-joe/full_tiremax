import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/device_state.dart';
import '../../reservation/data/reservation_repository.dart';

/// A JSON map kept on the device under [key].
class MapPref extends PrefNotifier<Map<String, dynamic>> {
  MapPref(String key) : super(key, const {});
  @override
  Map<String, dynamic> decode(Object? json) =>
      json is Map ? Map<String, dynamic>.from(json) : const {};

  /// Merge [patch] into the stored map (null values remove the key).
  void patch(Map<String, dynamic> patch) =>
      set({...state, ...patch}..removeWhere((_, v) => v == null));
  void clear() => set(empty);
}

/// Everything typed at checkout, kept on the device (web `tm_checkout_draft`):
/// type, customer_name, customer_phone, governorate_id, shipping_address,
/// branch_id, day, time, payment_method, addon {kind,id,prev}, skipOffer.
final checkoutDraftProvider = NotifierProvider<MapPref, Map<String, dynamic>>(
  () => MapPref('tm_checkout_draft'),
);

/// Last order placed on this device (web `tm_order_extra`): id, reference,
/// booking_at, service {id,name,price,booking_id}.
final orderExtraProvider = NotifierProvider<MapPref, Map<String, dynamic>>(
  () => MapPref('tm_order_extra'),
);

/// Cart-reminder consent (web `tm_remind`): consent, phone.
final remindProvider = NotifierProvider<MapPref, Map<String, dynamic>>(
  () => MapPref('tm_remind'),
);

/// Free branch slots ("10:00") of a day (web `bookings/branch/{id}/slots`).
final checkoutSlotsProvider = FutureProvider.autoDispose
    .family<List<String>, ({int branchId, String day})>((ref, key) async {
      final slots = await ref
          .watch(reservationRepositoryProvider)
          .fetchAvailableSlots(branchId: key.branchId, date: key.day);
      return [
        for (final s in slots)
          if (s.available) s.time,
      ];
    });
