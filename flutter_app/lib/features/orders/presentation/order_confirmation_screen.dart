import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/format.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../../auth/presentation/auth_sheet.dart';
import '../../auth/providers/auth_provider.dart';
import '../../checkout/data/checkout_math.dart';
import '../../checkout/data/checkout_repository.dart';
import '../../checkout/presentation/checkout_screen.dart'
    show alignmentService, findService, localPercent;
import '../../checkout/presentation/checkout_widgets.dart';
import '../../checkout/providers/checkout_draft.dart';
import '../../reservation/data/reservation_repository.dart';
import '../../services/data/services_repository.dart';
import '../../settings/data/public_settings_repository.dart';
import '../data/orders_repository.dart';
import '../models/order.dart';
import '../providers/orders_provider.dart';

/// Thank-you page of an order (web `checkout/confirm/[orderId]` → `Thanks`).
class OrderConfirmationScreen extends ConsumerWidget {
  const OrderConfirmationScreen({super.key, required this.orderId});

  final int orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(orderDetailProvider(orderId));
    return AppScaffold(
      title: context.l10n.tmCheckoutSummary,
      body: order.when(
        loading: () => const SkeletonList(),
        error: (e, _) => ErrorState(
          message: errorMessage(e),
          onRetry: () => ref.invalidate(orderDetailProvider(orderId)),
        ),
        data: (o) => ThanksView(order: o),
      ),
    );
  }
}

/// Web `Thanks`: receipt with the tracking steps, summary, the post-order
/// offer, the next-order coupon and the way on. [track] = arriving from the
/// track-order page: the steps start open.
class ThanksView extends ConsumerStatefulWidget {
  const ThanksView({super.key, required this.order, this.track = false});
  final Order order;
  final bool track;

  @override
  ConsumerState<ThanksView> createState() => _ThanksViewState();
}

class _ThanksViewState extends ConsumerState<ThanksView> {
  late bool _track = widget.track;
  String _copied = '';
  bool _busy = false;

  Future<void> _service(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } on DioException catch (e) {
      final err = e.error;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              err is ApiException ? err.message : context.l10n.tmCheckoutFailed,
            ),
          ),
        );
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final order = widget.order;
    final raw = orderJson[order.id];
    final stored = ref.watch(orderExtraProvider);
    final extra = stored['id'] == order.id ? stored : null;
    final extraService = extra?['service'] as Map?;
    final settings = ref.watch(publicSettingsProvider).value;
    final isLogged = ref.watch(isLoggedInProvider);

    final branch = order.type == 'basra';
    final visit =
        (raw?['booking'] as Map?)?['scheduled_at'] as String? ??
        extra?['booking_at'] as String?;
    final dead = ['cancelled', 'refunded'].contains(order.status);
    // the order can still take an addition only before it is prepared or paid
    final open =
        ['pending', 'confirmed'].contains(order.status) &&
        order.payment_status != 'paid';
    final qty = order.items.fold(0, (n, i) => n + i.quantity);
    final gift = raw?['next_order_coupon'] as Map?;
    final gauge = settings?.addonProduct;
    final services = branch && open ? ref.watch(servicesProvider).value : null;
    final found = visit == null
        ? null
        : findService(services, alignmentService);
    final alignId = extraService?['id'] as int? ?? found?.id;
    final alignName = extraService?['name'] as String? ?? found?.name;
    final alignPrice = extraService?['price'] as num? ?? found?.price;
    final fitted = order.installation_fee > 0 || qty >= 4;

    final payName = order.payment_method == 'installment'
        ? l.payInInstallments
        : order.payment_method == 'cod'
        ? (branch ? l.tmCheckoutCashBranch : l.tmCheckoutCashDelivery)
        : paymentMethodLabel(order.payment_method);
    final state = order.status == 'pending'
        ? l.tmTrackStepWaiting
        : order.status == 'confirmed'
        ? l.tmTrackStepConfirmed
        : statusLabel(order.status);
    final bank = order.bank_details;
    final bankRows = [
      (l.bankName, bank?['bank_name']),
      (l.accountName, bank?['account_name']),
      (l.accountNumber, bank?['account_number']),
      ('IBAN', bank?['iban']),
      ('SWIFT', bank?['swift']),
    ].where((r) => (r.$2 ?? '').isNotEmpty).toList();
    const white = TextStyle(color: Colors.white, height: 1.6);
    const gap = SizedBox(height: 14);

    Map<String, dynamic> extraWith(Map? service) => {
      'id': order.id,
      'reference': order.reference,
      'booking_at': ?visit,
      'service': ?service,
    };

    Widget? next;
    if (branch && alignId != null && (extraService != null || open)) {
      next = OfferCard(
        tag: l.tmCheckoutOfferBeforePrep,
        added: extraService != null,
        busy: _busy,
        title: alignName!,
        sub: l.tmCheckoutOfferAlignSub,
        image: found?.image_url,
        price: formatIqd(alignPrice!),
        priceNote: l.tmCheckoutOfferPayAtBranch,
        before: formatIqd(order.total),
        after: formatIqd(order.total + alignPrice),
        action: l.tmCheckoutOfferAddAfter,
        onAction: () => _service(() async {
          final id = await ref
              .read(checkoutRepositoryProvider)
              .bookService(
                branchId: order.branch!.id,
                serviceId: alignId,
                orderId: order.id,
                scheduledAt: visit!,
                customerName: order.customer_name,
                customerPhone: order.customer_phone,
                locale: ref.read(localeProvider).languageCode,
              );
          ref
              .read(orderExtraProvider.notifier)
              .set(
                extraWith({
                  'id': alignId,
                  'name': alignName,
                  'price': alignPrice,
                  'booking_id': id,
                }),
              );
        }),
        onRemove: open && extraService?['booking_id'] != null
            ? () => _service(() async {
                await ref
                    .read(reservationRepositoryProvider)
                    .cancelBooking(extraService!['booking_id'] as int);
                ref.read(orderExtraProvider.notifier).set(extraWith(null));
              })
            : null,
      );
    } else if (branch && !dead) {
      next = Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: Text(l.tmCheckoutOfferServicesHint, style: tmSmall)),
          TmButton(
            label: l.tmCheckoutOfferServices,
            style: TmButtonStyle.outline,
            expand: false,
            onPressed: () => context.go('/services'),
          ),
        ],
      );
    } else if (!dead &&
        gauge != null &&
        gauge.stock > 0 &&
        !order.items.any((i) => i.product_id == gauge.id)) {
      next = OfferCard(
        tag: l.tmCheckoutOfferNextTime,
        title: gauge.name,
        sub: l.tmCheckoutOfferGaugeSub,
        image: gauge.image,
        price: formatIqd(gauge.price),
        action: l.tmCheckoutOfferViewGauge,
        onAction: () => context.push('/product/${gauge.id}'),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.gutter),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.ink,
            borderRadius: BorderRadius.circular(AppRadii.panel),
          ),
          child: Column(
            children: [
              Container(
                width: 58,
                height: 58,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: TmIcon(
                  dead ? TmIcons.close : TmIcons.check,
                  size: 30,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '${l.tmThanksTitle}\n${dead
                    ? l.tmThanksCancelled
                    : order.status == 'pending'
                    ? l.tmThanksReceived
                    : l.tmThanksConfirmed}',
                textAlign: TextAlign.center,
                style: white.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Text.rich(
                TextSpan(
                  text: '${l.tmThanksNumber} ',
                  children: [
                    TextSpan(
                      text:
                          '${String.fromCharCode(0x2066)}#${order.reference}${String.fromCharCode(0x2069)}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    TextSpan(text: ' · $state'),
                  ],
                ),
                key: const Key('thanks-number'),
                textAlign: TextAlign.center,
                style: white,
              ),
              const SizedBox(height: 12),
              Text(
                branch
                    ? [
                        fitted ? l.tmThanksPickupFit : l.tmThanksPickup,
                        if (order.branch != null) order.branch!.name,
                        if (visit != null) ...baghdadText(visit).split(' '),
                      ].join(' · ')
                    : l.tmThanksDeliverTo(order.governorate?.name ?? ''),
                textAlign: TextAlign.center,
                style: white.copyWith(fontWeight: FontWeight.w700),
              ),
              if (order.payment_method != 'cod')
                Text(
                  '$payName · ${statusLabel(order.payment_status)}',
                  textAlign: TextAlign.center,
                  style: white.copyWith(fontSize: 14),
                ),
              if (order.tracking_number != null)
                Text(
                  '${l.tmTrackTracking} ${[order.shipping_company, order.tracking_number].nonNulls.join(' · ')}',
                  textAlign: TextAlign.center,
                  style: white.copyWith(fontSize: 14),
                ),
              const SizedBox(height: 12),
              TmButton(
                label: _track ? l.tmThanksHideTrack : l.tmThanksTrack,
                expand: false,
                onPressed: () => setState(() => _track = !_track),
              ),
              if (_track) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: TrackSteps(status: order.status, branch: branch),
                ),
              ],
            ],
          ),
        ),
        gap,
        TmPanel(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: FlowTitle(l.tmCheckoutSummary),
              ),
              gap,
              for (final i in order.items) ...[
                FlowItem(
                  image: i.image,
                  name: i.product_name,
                  detail: '${i.quantity} × ${formatIqd(i.unit_price)}',
                  total: formatIqd(i.total),
                ),
                gap,
              ],
              if (extraService != null) ...[
                FlowRow(
                  '${extraService['name']} (${l.tmCheckoutOfferPayAtBranch})',
                  formatIqd(extraService['price'] as num),
                ),
                gap,
              ],
              FlowRow(l.tmCheckoutSubtotal, formatIqd(order.subtotal)),
              gap,
              FlowRow(
                l.tmCheckoutDiscount,
                order.discount > 0
                    ? '− ${formatIqd(order.discount)}'
                    : formatIqd(0),
                ok: order.discount > 0,
              ),
              gap,
              FlowRow(
                l.tmCheckoutShipping,
                branch
                    ? l.tmCheckoutFromBranch
                    : order.shipping_fee > 0
                    ? formatIqd(order.shipping_fee)
                    : l.tmCheckoutFree,
              ),
              if (branch && fitted) ...[
                gap,
                FlowRow(
                  l.tmCheckoutFitting,
                  order.installation_fee > 0
                      ? formatIqd(order.installation_fee)
                      : l.tmCheckoutFree,
                ),
              ],
              gap,
              FlowRow(l.tmCheckoutTotal, formatIqd(order.total), sum: true),
              gap,
              FlowRow(l.tmCheckoutPayment, payName),
              if (order.payment_method == 'installment') ...[
                gap,
                FlowRow(
                  l.dueToday,
                  '${formatIqd(order.down_payment ?? 0)} · ${order.installment_months} × ${formatIqd(order.installment_amount ?? 0)}',
                ),
              ],
              if (bank != null) ...[
                gap,
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF6DE),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l.payBankTransfer,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        l.transferTotalTo(formatNumber(order.total)),
                        style: tmSmall,
                      ),
                      for (final r in bankRows)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(r.$1, style: tmSmall),
                            Flexible(
                              child: SelectableText(
                                r.$2!,
                                textDirection: TextDirection.ltr,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        if (next != null) ...[gap, next],
        if (gift != null) ...[
          gap,
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.ink,
              borderRadius: BorderRadius.circular(AppRadii.panel),
            ),
            child: Column(
              children: [
                Text(
                  l.tmThanksVoucherTitle(
                    localPercent(
                      num.tryParse('${gift['discount_percent']}') ?? 0,
                    ),
                  ),
                  textAlign: TextAlign.center,
                  style: white.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: SelectableText(
                        '${gift['code']}',
                        key: const Key('thanks-coupon'),
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 22,
                          letterSpacing: 1,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    TmButton(
                      label: l.tmThanksVoucherCopy,
                      expand: false,
                      onPressed: () async {
                        try {
                          await Clipboard.setData(
                            ClipboardData(text: '${gift['code']}'),
                          );
                          _copied = l.tmThanksVoucherCopied;
                        } catch (_) {
                          _copied = l.tmThanksVoucherManual;
                        }
                        if (mounted) setState(() {});
                      },
                    ),
                  ],
                ),
                if (_copied.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(_copied, style: white),
                  ),
                const SizedBox(height: 12),
                Text(
                  l.tmThanksVoucherTerms(
                    baghdadText('${gift['expires_at']}').substring(0, 10),
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFFEEEEEE),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
        gap,
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 10,
          children: [
            TmButton(
              label: l.tmThanksContinue,
              style: TmButtonStyle.dark,
              expand: false,
              onPressed: () => context.go('/store'),
            ),
            if (isLogged)
              TmButton(
                label: l.tmThanksAccount,
                style: TmButtonStyle.outline,
                expand: false,
                onPressed: () => context.go('/profile'),
              )
            else if (order.is_guest)
              TmButton(
                label: l.tmThanksSignup,
                style: TmButtonStyle.outline,
                expand: false,
                onPressed: () => showAuthSheet(context),
              ),
          ],
        ),
        gap,
        // the floating help button is hidden on this page: keep WhatsApp one tap away
        TmButton(
          label: l.tmThanksWhatsapp,
          style: TmButtonStyle.whatsapp,
          onPressed: () => showWhatsAppHelp(
            context,
            lead: l.tmThanksHelp('#${order.reference}'),
          ),
        ),
      ],
    );
  }
}
