import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../../services/presentation/tm_page_bits.dart';
import '../data/reservation_repository.dart';
import '../models/reservation.dart';
import 'profile_reservation_detail_screen.dart';

/// Web `/profile/reservation` (`account/Bookings.tsx`): heading + "book a new
/// service", chips (filter the loaded page: the endpoint has no status
/// filter), booking cards with reschedule / cancel / details.
class ProfileReservationsScreen extends ConsumerStatefulWidget {
  const ProfileReservationsScreen({super.key});

  @override
  ConsumerState<ProfileReservationsScreen> createState() =>
      _ProfileReservationsScreenState();
}

class _ProfileReservationsScreenState
    extends ConsumerState<ProfileReservationsScreen> {
  int _page = 1;
  String _filter = 'all';

  bool _matches(Reservation r) => switch (_filter) {
    'upcoming' => isBookingActive(r.status),
    'cancelled' => r.status == 'cancelled',
    'past' => !isBookingActive(r.status) && r.status != 'cancelled',
    _ => true,
  };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final async = ref.watch(bookingsListProvider(_page));
    final page = async.value;
    final shown = (page?.items ?? const <Reservation>[]).where(_matches);

    return TmPage(
      title: l.myBookings,
      gap: 14,
      onRefresh: () => ref.refresh(bookingsListProvider(_page).future),
      children: [
        AcHead(
          title: l.myBookings,
          text: l.manageBookingsDescription,
          action: TmButton(
            label: l.bookNewService,
            onPressed: () => context.go('/services'),
          ),
        ),
        if (page == null)
          async.hasError
              ? ErrorState(
                  message: l.unexpectedError,
                  onRetry: () => ref.invalidate(bookingsListProvider(_page)),
                )
              : const SkeletonList(
                  itemCount: 3,
                  itemHeight: 150,
                  shrinkWrap: true,
                )
        else if (page.items.isEmpty)
          TmPanel(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.noBookingYet, style: tmH2, textAlign: TextAlign.center),
                const SizedBox(height: 6),
                Text(
                  l.tmAccountNoBookingsHint,
                  style: tmBody,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
        else ...[
          AcChips(
            items: [
              ('all', l.all),
              ('upcoming', l.tmAccountUpcoming),
              ('past', l.tmAccountPast),
              ('cancelled', l.cancelled),
            ],
            value: _filter,
            onChanged: (f) => setState(() => _filter = f),
          ),
          if (shown.isEmpty)
            Text(
              l.tmAccountNothingHere,
              style: tmBody,
              textAlign: TextAlign.center,
            ),
          for (final r in shown) _BookingCard(reservation: r),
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

class _BookingCard extends ConsumerWidget {
  const _BookingCard({required this.reservation});

  final Reservation reservation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final r = reservation;
    final when = r.scheduled_at.toLocal();
    final active = isBookingActive(r.status);
    final card = TmPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            runSpacing: 6,
            children: [
              Text(
                r.service.name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              TmStatusTag(r.status),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${l.bookingNumber}: ${ltrIso(r.reference)}',
            style: const TextStyle(fontSize: 13, color: AppColors.muted),
          ),
          const SizedBox(height: 8),
          Text(
            '${tmDate('EEEE d MMMM yyyy', when)} · ${tmDate('h:mm a', when)}\n'
            '${[r.branch.name, r.branch.address].where((x) => x.isNotEmpty).join(' · ')}',
            style: tmMuted.copyWith(color: AppColors.ink),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 9,
            runSpacing: 9,
            children: [
              if (active) ...[
                TmButton(
                  label: l.reschedule,
                  style: TmButtonStyle.outline,
                  expand: false,
                  height: 44,
                  onPressed: () =>
                      ProfileReservationDetailScreen.confirmReschedule(
                        context,
                        ref,
                        r,
                      ),
                ),
                TmButton(
                  label: l.cancelBooking,
                  style: TmButtonStyle.outline,
                  expand: false,
                  height: 44,
                  onPressed: () => ProfileReservationDetailScreen.confirmCancel(
                    context,
                    ref,
                    r.id,
                  ),
                ),
              ],
              TmButton(
                label: l.viewDetails,
                expand: false,
                height: 44,
                onPressed: () => context.push('/profile/reservations/${r.id}'),
              ),
            ],
          ),
        ],
      ),
    );
    if (!active) return card;
    // web `.ac-book.on`: a yellow bar on top of bookings that are still open
    return ClipRRect(
      borderRadius: BorderRadius.circular(17),
      child: Stack(
        children: [
          card,
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(height: 5, color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}
