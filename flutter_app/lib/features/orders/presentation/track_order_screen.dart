import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/format.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../../checkout/presentation/checkout_widgets.dart';
import '../../checkout/providers/checkout_draft.dart';
import '../../reservation/data/reservation_repository.dart';
import '../../reservation/models/reservation.dart';
import '../data/orders_repository.dart';
import '../models/order.dart';
import 'order_confirmation_screen.dart';

/// Order / booking lookup by reference + phone (web `TrackOrder`); [type]
/// only decides which one is tried first. A found order opens its thank-you
/// page with the tracking steps shown.
class TrackOrderScreen extends ConsumerStatefulWidget {
  const TrackOrderScreen({this.reference, this.phone, this.type, super.key});

  final String? reference;
  final String? phone;
  final String? type;

  @override
  ConsumerState<TrackOrderScreen> createState() => _TrackOrderScreenState();
}

class _TrackOrderScreenState extends ConsumerState<TrackOrderScreen> {
  late final _reference = TextEditingController(text: widget.reference ?? '');
  late final _phone = TextEditingController(text: widget.phone ?? '');
  Order? _order;
  Reservation? _booking;
  String _error = '';
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    // opened from a message link (?reference=&phone=): look it up straight away
    if ((widget.reference ?? '').isNotEmpty &&
        (widget.phone ?? '').isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _search());
    }
  }

  @override
  void dispose() {
    _reference.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final l = context.l10n;
    final reference = _reference.text.trim().replaceFirst(RegExp('^#'), '');
    final phone = _phone.text.trim();
    if (reference.isEmpty || phone.isEmpty) {
      return setState(() => _error = l.tmCheckoutRequired);
    }
    setState(() {
      _error = '';
      _order = null;
      _booking = null;
      _loading = true;
    });
    Order? order;
    Reservation? booking;
    var error = '';
    try {
      for (final kind
          in widget.type == 'booking'
              ? const ['booking', 'order']
              : const ['order', 'booking']) {
        try {
          if (kind == 'order') {
            order = await ref
                .read(ordersRepositoryProvider)
                .trackOrder(reference, phone);
          } else {
            booking = await ref
                .read(reservationRepositoryProvider)
                .trackBooking(reference, phone);
          }
          break;
        } on DioException catch (e) {
          if (e.response?.statusCode != 404) rethrow;
        }
      }
      if (order == null && booking == null) error = l.tmTrackNotFound;
    } catch (_) {
      error = l.tmCheckoutFailed;
    }
    if (!mounted) return;
    setState(() {
      _order = order;
      _booking = booking;
      _error = error;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    // the last order placed on this device is offered first
    final last = ref.watch(orderExtraProvider)['reference'] as String?;
    if (_reference.text.isEmpty && last != null && widget.reference == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _reference.text.isEmpty) _reference.text = last;
      });
    }
    if (_order != null) {
      return AppScaffold(
        title: l.tmTrackTitle,
        body: ThanksView(order: _order!, track: true),
      );
    }
    final b = _booking;
    return AppScaffold(
      title: l.tmTrackTitle,
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.gutter),
        children: [
          TmPanel(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: Column(
              children: [
                Text(
                  l.tmTrackTitle,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l.tmTrackIntro,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 16),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 260),
                  child: Column(
                    children: [
                      TextField(
                        key: const Key('track-reference'),
                        controller: _reference,
                        textDirection: TextDirection.ltr,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          hintText: l.tmTrackReference,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        key: const Key('track-phone'),
                        controller: _phone,
                        keyboardType: TextInputType.phone,
                        textDirection: TextDirection.ltr,
                        decoration: InputDecoration(hintText: l.tmTrackPhone),
                        onSubmitted: (_) => _search(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                TmButton(
                  label: l.tmThanksTrack,
                  expand: false,
                  onPressed: _loading ? null : _search,
                ),
                if (_loading || _error.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      _loading ? l.tmCheckoutLoading : _error,
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),
          ),
          if (b != null) ...[
            const SizedBox(height: 14),
            TmPanel(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      LtrText(
                        '#${b.reference}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        formatDateLocalized(
                          'd MMM y · HH:mm',
                          b.scheduled_at.toLocal(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TrackSteps(status: b.status, branch: true),
                  Text('${b.service.name} · ${b.branch.name}'),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
