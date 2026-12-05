import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/format.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../../addresses/providers/addresses_provider.dart';
import '../../auth/providers/auth_provider.dart';
import '../../favorites/providers/favorites_list_provider.dart';
import '../../orders/providers/orders_provider.dart';
import '../../reservation/data/reservation_repository.dart';

/// Website profile dashboard cards (Figma "28 Profile — dashboard"):
/// PersonalInfoCard, RecentOrders, ReservationComingCard, FavProductSection.
class ProfileDashboard extends StatelessWidget {
  const ProfileDashboard({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SizedBox(height: AppSpacing.lg),
      _PersonalInfo(),
      SizedBox(height: AppSpacing.md),
      _RecentOrders(),
      SizedBox(height: AppSpacing.md),
      _UpcomingBooking(),
      SizedBox(height: AppSpacing.md),
      _Favorites(),
    ],
  );
}

class _Card extends StatelessWidget {
  const _Card({
    required this.title,
    this.action,
    this.onAction,
    required this.child,
  });
  final String title;
  final String? action;
  final VoidCallback? onAction;
  final Widget child;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(title, style: AppTextStyles.section)),
            if (action != null)
              TextButton(
                onPressed: onAction,
                child: Text(
                  action!,
                  style: const TextStyle(color: AppColors.onPrimary),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        child,
      ],
    ),
  );
}

Widget _kv(String k, String v) => Padding(
  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(k, style: AppTextStyles.caption),
      Text(v.isEmpty ? '-' : v, style: AppTextStyles.bodyStrong),
    ],
  ),
);

class _PersonalInfo extends ConsumerWidget {
  const _PersonalInfo();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = ref.watch(customerProvider);
    final addresses = ref.watch(addressesProvider).value ?? const [];
    final primary =
        addresses.where((a) => a.is_default).firstOrNull ??
        addresses.firstOrNull;
    return _Card(
      title: l.personalInformation,
      action: l.edit,
      onAction: () => context.push('/profile/settings'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _kv(l.fullName, c?.name ?? ''),
          _kv(l.phoneNumber, c?.phone ?? ''),
          _kv(l.primaryAddress, primary?.address ?? ''),
        ],
      ),
    );
  }
}

class _RecentOrders extends ConsumerWidget {
  const _RecentOrders();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final orders = ref.watch(ordersListProvider((status: null, page: 1)));
    return _Card(
      title: l.recentOrders,
      action: l.viewAll,
      onAction: () => context.push('/profile/orders'),
      child: orders.when(
        loading: () => const ShimmerBox(height: 56),
        error: (_, _) =>
            Text(l.somethingWentWrong, style: AppTextStyles.caption),
        data: (page) => page.items.isEmpty
            ? Text(l.noOrdersYet, style: AppTextStyles.caption)
            : Column(
                children: [
                  for (final o in page.items.take(3))
                    InkWell(
                      onTap: () => context.push('/profile/orders/${o.id}'),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.sm,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${l.orderNumber} ${o.reference}',
                                    style: AppTextStyles.bodyStrong,
                                  ),
                                  Text(
                                    formatIqd(o.total),
                                    style: AppTextStyles.caption,
                                  ),
                                ],
                              ),
                            ),
                            StatusPill(
                              label: statusLabel(o.status),
                              color: statusColor(o.status),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

class _UpcomingBooking extends ConsumerWidget {
  const _UpcomingBooking();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final bookings = ref.watch(bookingsListProvider(1));
    return _Card(
      title: l.upcomingBookings,
      action: l.viewAll,
      onAction: () => context.push('/profile/reservations'),
      child: bookings.when(
        loading: () => const ShimmerBox(height: 56),
        error: (_, _) =>
            Text(l.somethingWentWrong, style: AppTextStyles.caption),
        data: (page) {
          final now = DateTime.now();
          final next =
              page.items
                  .where(
                    (b) =>
                        b.scheduled_at.isAfter(now) && b.status != 'cancelled',
                  )
                  .toList()
                ..sort((a, b) => a.scheduled_at.compareTo(b.scheduled_at));
          if (next.isEmpty)
            return Text(l.noReservationYet, style: AppTextStyles.caption);
          final b = next.first;
          return InkWell(
            onTap: () => context.push('/profile/reservations/${b.id}'),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.primarySubtle,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.primary,
                    child: Icon(
                      Icons.calendar_month,
                      color: AppColors.chrome,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(b.service.name, style: AppTextStyles.bodyStrong),
                        Text(
                          '${formatDateLocalized('EEE d MMM · HH:mm', b.scheduled_at.toLocal())} · ${b.branch.name}',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Favorites extends ConsumerWidget {
  const _Favorites();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final favs = ref.watch(favoritesListProvider);
    return _Card(
      title: l.favorites,
      action: l.viewAll,
      onAction: () => context.push('/favorites'),
      child: favs.when(
        loading: () => const ShimmerBox(height: 140),
        error: (_, _) =>
            Text(l.somethingWentWrong, style: AppTextStyles.caption),
        data: (items) => items.isEmpty
            ? Text(l.noFavoriteProducts, style: AppTextStyles.caption)
            : SizedBox(
                height: 170,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: items.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: AppSpacing.md),
                  itemBuilder: (_, i) {
                    final p = items[i];
                    return InkWell(
                      onTap: () => context.push('/product/${p.id}'),
                      child: SizedBox(
                        width: 120,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: ColoredBox(
                                color: AppColors.gray4,
                                child: SizedBox(
                                  width: 120,
                                  height: 100,
                                  child: AppNetworkImage(
                                    url: p.primary_image,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              p.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.label,
                            ),
                            Text(
                              formatIqd(p.effective_price ?? p.price),
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
      ),
    );
  }
}
