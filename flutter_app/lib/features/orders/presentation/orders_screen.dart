import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../../services/presentation/tm_page_bits.dart';
import '../models/order.dart';
import '../providers/orders_provider.dart';

/// Web `/profile/orders` (`account/Orders.tsx`): heading with the count,
/// status chips (server-side filter), order cards, pager.
class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  String _status = '';
  int _page = 1;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final key = (status: _status.isEmpty ? null : _status, page: _page);
    final async = ref.watch(ordersListProvider(key));
    final page = async.value;

    return TmPage(
      title: l.myOrders,
      gap: 14,
      onRefresh: () => ref.refresh(ordersListProvider(key).future),
      children: [
        AcHead(
          title: l.myOrders,
          text: '${l.youHave} ${page?.total ?? 0} ${l.tmAccountOrdersUnit}',
        ),
        AcChips(
          items: [
            ('', l.all),
            ('processing', l.processing),
            ('on_the_way', l.onTheWay),
            ('delivered', l.delivered),
            ('cancelled', l.cancelled),
          ],
          value: _status,
          onChanged: (s) => setState(() {
            _status = s;
            _page = 1;
          }),
        ),
        if (page == null)
          async.hasError
              ? ErrorState(
                  message: l.unexpectedError,
                  onRetry: () => ref.invalidate(ordersListProvider(key)),
                )
              : const SkeletonList(
                  itemCount: 3,
                  itemHeight: 130,
                  shrinkWrap: true,
                )
        else if (page.items.isEmpty)
          TmPanel(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Text(l.noOrdersYet, style: tmH2, textAlign: TextAlign.center),
                const SizedBox(height: 6),
                Text(
                  l.tmAccountNoOrdersHint,
                  style: tmBody,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                TmButton(
                  label: l.tmAccountShopNow,
                  expand: false,
                  onPressed: () => context.go('/store'),
                ),
              ],
            ),
          )
        else ...[
          for (final o in page.items) _OrderCard(order: o),
          if (page.lastPage > 1)
            PagerBar(
              current: page.currentPage,
              last: page.lastPage,
              onPage: (p) => setState(() => _page = p),
            ),
        ],
      ],
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final first = order.items.isEmpty ? null : order.items.first;
    final date = DateTime.tryParse(order.placed_at)?.toLocal();
    void open() => context.push('/profile/orders/${order.id}');
    return TmPanel(
      onTap: open,
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFFF6F6F6),
              borderRadius: BorderRadius.circular(10),
            ),
            clipBehavior: Clip.antiAlias,
            child: AppNetworkImage(url: first?.image, fit: BoxFit.contain),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // web `.tm-row`: wraps when the name and the tag do not fit
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Text(
                      first == null
                          ? ''
                          : '${first.product_name} × ${first.quantity}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    TmStatusTag(order.status),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  [
                    '${l.orderNumber} ${ltrIso('#${order.reference}')}',
                    date == null ? order.placed_at : tmDate('d MMM yyyy', date),
                    if (order.items.length > 1)
                      l.tmAccountMoreItems(order.items.length - 1),
                  ].join(' · '),
                  style: const TextStyle(fontSize: 13, color: AppColors.muted),
                ),
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Text(
                      formatIqd(order.total),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    TmButton(
                      label: l.viewDetails,
                      expand: false,
                      height: 44,
                      fontSize: 14,
                      onPressed: open,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
