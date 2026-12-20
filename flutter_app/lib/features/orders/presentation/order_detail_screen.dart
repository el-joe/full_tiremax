import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../../checkout/presentation/checkout_widgets.dart';
import '../../product/presentation/write_review_sheet.dart';
import '../../services/presentation/tm_page_bits.dart';
import '../data/orders_repository.dart';
import '../models/order.dart';
import '../providers/orders_provider.dart';

const _gap = SizedBox(height: 14);

/// Web `/profile/orders/[id]` (`account/OrderDetail.tsx`): the thank-you
/// page's receipt layout — summary, tracking, address, cancellation reason,
/// product ratings, cancel + help.
class OrderDetailScreen extends ConsumerWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final int orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final async = ref.watch(orderDetailProvider(orderId));
    final order = async.value;
    return TmPage(
      title: l.orderDetails,
      gap: 16,
      onRefresh: () => ref.refresh(orderDetailProvider(orderId).future),
      children: [
        AcHead(title: l.orderDetails, text: l.orderDetailsDescription),
        if (order == null)
          async.hasError
              ? ErrorState(
                  message: l.unexpectedError,
                  onRetry: () => ref.invalidate(orderDetailProvider(orderId)),
                )
              : const SkeletonList(
                  itemCount: 3,
                  itemHeight: 140,
                  shrinkWrap: true,
                )
        else
          ..._sections(context, ref, order),
      ],
    );
  }

  List<Widget> _sections(BuildContext context, WidgetRef ref, Order order) {
    final l = context.l10n;
    // fields the freezed model lacks: `cancellation_reason`, `items[].reviewed`
    final raw = orderJson[order.id];
    final reason = raw?['cancellation_reason'] as String? ?? '';
    final reviewed = {
      for (final i in (raw?['items'] as List? ?? const []))
        if (i is Map && i['reviewed'] == true) i['id'],
    };
    final branch = order.type == 'basra';
    final qty = order.items.fold(0, (n, i) => n + i.quantity);
    final percent = order.subtotal > 0
        ? (order.discount / order.subtotal * 10000).round() / 100
        : 0;
    final payName = order.payment_method == 'installment'
        ? l.payInInstallments
        : order.payment_method == 'cod'
        ? (branch ? l.tmCheckoutCashBranch : l.tmCheckoutCashDelivery)
        : paymentMethodLabel(order.payment_method);
    final bank = order.bank_details;
    final placed = DateTime.tryParse(order.placed_at)?.toLocal();
    Widget box(List<Widget> children, {Color? color}) => TmPanel(
      padding: const EdgeInsets.all(16),
      color: color ?? AppColors.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
    Widget title(String text) => Align(
      alignment: AlignmentDirectional.centerStart,
      child: FlowTitle(text),
    );

    return [
      box([
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 6,
          children: [
            FlowTitle('${l.orderSummary} ${ltrIso('#${order.reference}')}'),
            TmStatusTag(order.status),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          '${l.date}: ${placed == null ? order.placed_at : tmDate('d MMM yyyy', placed)}',
          style: tmSmall,
        ),
        _gap,
        for (final i in order.items) ...[
          InkWell(
            // 0: the product was deleted after the order
            onTap: i.product_id == 0
                ? null
                : () => context.push('/product/${i.product_id}'),
            child: FlowItem(
              image: i.image,
              name: i.product_name,
              detail: '${i.quantity} × ${formatIqd(i.unit_price)}',
              total: formatIqd(i.total),
            ),
          ),
          _gap,
        ],
        FlowRow(l.tmCheckoutSubtotal, formatIqd(order.subtotal)),
        if (order.discount > 0) ...[
          _gap,
          FlowRow(
            '${l.tmCheckoutDiscount}${percent > 0 ? ' (${ltrIso('${formatNumber(percent)}%')})' : ''}',
            '− ${formatIqd(order.discount)}',
            ok: true,
          ),
        ],
        _gap,
        FlowRow(
          l.tmCheckoutShipping,
          branch
              ? l.tmCheckoutFromBranch
              : order.shipping_fee > 0
              ? formatIqd(order.shipping_fee)
              : l.tmCheckoutFree,
        ),
        if (branch && (order.installation_fee > 0 || qty >= 4)) ...[
          _gap,
          FlowRow(
            l.tmCheckoutFitting,
            order.installation_fee > 0
                ? formatIqd(order.installation_fee)
                : l.tmCheckoutFree,
          ),
        ],
        _gap,
        FlowRow(l.tmCheckoutTotal, formatIqd(order.total), sum: true),
        _gap,
        FlowRow(l.tmCheckoutPayment, payName),
        if (order.payment_method == 'installment') ...[
          _gap,
          FlowRow(
            l.dueToday,
            '${formatIqd(order.down_payment ?? 0)} · ${order.installment_months} × ${formatIqd(order.installment_amount ?? 0)}',
          ),
        ],
        if (bank != null) ...[
          _gap,
          FlowBank(
            header: [
              Text(
                l.payBankTransfer,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              Text(
                l.transferTotalTo(formatNumber(order.total)),
                style: tmSmall,
              ),
            ],
            rows: [
              for (final (label, key) in [
                (l.bankName, 'bank_name'),
                (l.accountName, 'account_name'),
                (l.accountNumber, 'account_number'),
                ('IBAN', 'iban'),
                ('SWIFT', 'swift'),
              ])
                if ((bank[key] ?? '').isNotEmpty) (label, bank[key]!),
            ],
          ),
        ],
      ]),
      box([
        title(l.tmAccountTracking),
        _gap,
        TrackSteps(status: order.status, branch: branch),
        if ((order.shipping_company ?? '').isNotEmpty) ...[
          _gap,
          FlowRow(l.tmAccountCarrier, order.shipping_company!),
        ],
        if ((order.tracking_number ?? '').isNotEmpty) ...[
          _gap,
          Row(
            children: [
              Expanded(
                child: Text(
                  l.tmAccountTrackingNo,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
              SelectableText(
                order.tracking_number!,
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ]),
      box([
        title(branch ? l.branchPickup : l.deliveryAddress),
        const SizedBox(height: 8),
        if (branch) ...[
          Text(
            order.branch?.name ?? '',
            style: tmBody.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(
            [
              order.branch?.address ?? '',
              ltrIso(order.branch?.phone ?? ''),
            ].where((x) => x.isNotEmpty).join('\n'),
            style: tmBody,
          ),
        ] else
          Text(
            '${order.shipping_address ?? ''}\n${ltrIso(order.customer_phone)}',
            style: tmBody,
          ),
      ]),
      if (order.status == 'cancelled' && reason.isNotEmpty)
        // web `.ac-reason`
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFFDF1EF),
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: const Color(0xFFE7B8B1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.tmAccountCancelReason, style: tmH3),
              Text(reason, style: tmBody),
            ],
          ),
        ),
      if (const ['delivered', 'completed'].contains(order.status))
        box([
          title(l.tmAccountRateTitle),
          const SizedBox(height: 6),
          Text(l.tmAccountRateText, style: tmSmall),
          for (final i in order.items)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      i.product_name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  if (reviewed.contains(i.id))
                    _Tag(l.tmAccountRated)
                  else if (i.product_id != 0)
                    TmButton(
                      label: l.tmAccountRate,
                      expand: false,
                      height: 44,
                      fontSize: 14,
                      onPressed: () async {
                        await showWriteReviewSheet(
                          context,
                          i.product_id,
                          label: i.product_name,
                        );
                        ref.invalidate(orderDetailProvider(orderId));
                      },
                    ),
                ],
              ),
            ),
        ]),
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        children: [
          if (isOrderCancellable(order.status))
            FlowLink(
              l.cancelOrder,
              onTap: () => _confirmCancel(context, ref, order.id),
            ),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(l.tmAccountNeedHelp, style: const TextStyle(fontSize: 15)),
              const SizedBox(width: 6),
              TmLink(
                label: l.tmAccountContact,
                fontSize: 15,
                onTap: () => context.push('/contact'),
              ),
            ],
          ),
        ],
      ),
    ];
  }

  Future<void> _confirmCancel(
    BuildContext context,
    WidgetRef ref,
    int orderId,
  ) async {
    final l = context.l10n;
    final ok = await showConfirmDialog(
      context,
      title: l.cancelOrder,
      message: l.cancelOrderWarning,
      confirmLabel: l.cancelOrder,
      cancelLabel: l.keepOrder,
    );
    if (!ok) return;
    try {
      await ref.read(ordersRepositoryProvider).cancelOrder(orderId);
      ref.invalidate(orderDetailProvider(orderId));
      ref.invalidate(ordersListProvider);
    } catch (e) {
      if (context.mounted) {
        final message = e is ApiException
            ? e.message
            : context.l10n.couldNotCancelOrder;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    }
  }
}

/// Web `.tag` without the status mapping ("تم التقييم").
class _Tag extends StatelessWidget {
  const _Tag(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 3),
    decoration: BoxDecoration(
      color: const Color(0xFFEDF6EF),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: Color(0xFF09653A),
      ),
    ),
  );
}
