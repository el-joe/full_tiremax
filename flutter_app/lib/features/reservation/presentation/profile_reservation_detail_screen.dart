import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../../checkout/presentation/checkout_widgets.dart';
import '../../services/presentation/tm_page_bits.dart';
import '../data/reservation_repository.dart';
import '../models/reservation.dart';

/// A booking that can still change (web `isActive`).
bool isBookingActive(String status) =>
    status == 'pending' || status == 'confirmed';

/// GET /bookings/{id} detail. Cancel -> POST /bookings/{id}/cancel with a
/// confirm dialog. Reschedule -> a warning dialog explaining that
/// rescheduling cancels the current booking, then on confirm calls
/// POST /bookings/{id}/cancel and navigates to `/reservation?service_id=X&
/// branch_id=Y` pre-filled with the same service/branch so the user rebooks
/// (the backend has no separate reschedule endpoint; see
/// `frontend/components/dialogs/RescheduleReservationDialog.tsx`).
class ProfileReservationDetailScreen extends ConsumerWidget {
  const ProfileReservationDetailScreen({
    super.key,
    required this.reservationId,
  });

  final int reservationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final async = ref.watch(bookingDetailProvider(reservationId));
    final r = async.value;
    const gap = SizedBox(height: 14);
    Widget box(List<Widget> children) => TmPanel(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
    Widget title(String text) => Align(
      alignment: AlignmentDirectional.centerStart,
      child: FlowTitle(text),
    );

    return TmPage(
      title: l.bookingDetail,
      gap: 16,
      onRefresh: () => ref.refresh(bookingDetailProvider(reservationId).future),
      children: [
        AcHead(title: l.bookingDetail, text: l.tmAccountBookingText),
        if (r == null)
          async.hasError
              ? ErrorState(
                  message: l.unexpectedError,
                  onRetry: () =>
                      ref.invalidate(bookingDetailProvider(reservationId)),
                )
              : const SkeletonList(
                  itemCount: 2,
                  itemHeight: 160,
                  shrinkWrap: true,
                )
        else ...[
          box([
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [FlowTitle(r.service.name), TmStatusTag(r.status)],
            ),
            gap,
            FlowRow(l.bookingNumber, ltrIso(r.reference)),
            gap,
            FlowRow(
              l.date,
              tmDate('EEEE d MMMM yyyy', r.scheduled_at.toLocal()),
            ),
            gap,
            FlowRow(
              l.tmAccountTime,
              tmDate('h:mm a', r.scheduled_at.toLocal()),
            ),
            gap,
            FlowRow(l.duration, l.minutesCount(r.duration_minutes)),
            gap,
            FlowRow(l.price, formatIqd(r.service.price), sum: true),
            if ((r.customer_notes ?? '').isNotEmpty) ...[
              gap,
              Text(
                l.tmAccountNotes,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              Text(r.customer_notes!, style: tmBody),
            ],
          ]),
          box([
            title(l.tmAccountBookingStatus),
            gap,
            TrackSteps(status: r.status, branch: true),
          ]),
          box([
            title(r.branch.name),
            const SizedBox(height: 8),
            Text(
              [
                r.branch.address,
                if (r.branch.phone.isNotEmpty) ltrIso(r.branch.phone),
              ].where((x) => x.isNotEmpty).join('\n'),
              style: tmBody,
            ),
          ]),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            children: [
              // web `isActive`: only a pending / confirmed booking can still change
              if (isBookingActive(r.status)) ...[
                FlowLink(
                  l.reschedule,
                  color: AppColors.ink,
                  onTap: () => confirmReschedule(context, ref, r),
                ),
                FlowLink(
                  l.cancelBooking,
                  onTap: () => confirmCancel(context, ref, r.id),
                ),
              ],
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    l.tmAccountNeedHelp,
                    style: const TextStyle(fontSize: 15),
                  ),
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
        ],
      ],
    );
  }

  static Future<void> confirmCancel(
    BuildContext context,
    WidgetRef ref,
    int id,
  ) async {
    final l = context.l10n;
    final ok = await showConfirmDialog(
      context,
      title: l.cancelBooking,
      message: l.cancelBookingWarning,
      confirmLabel: l.cancelBooking,
      cancelLabel: l.keepBooking,
    );
    if (!ok) return;
    try {
      await ref.read(reservationRepositoryProvider).cancelBooking(id);
      ref.invalidate(bookingDetailProvider(id));
      ref.invalidate(bookingsListProvider);
    } catch (e) {
      if (context.mounted) {
        final message = e is ApiException
            ? e.message
            : context.l10n.couldNotCancelBooking;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    }
  }

  static Future<void> confirmReschedule(
    BuildContext context,
    WidgetRef ref,
    Reservation reservation,
  ) async {
    final l = context.l10n;
    final ok = await showConfirmDialog(
      context,
      title: l.rescheduleBooking,
      message: l.rescheduleBookingWarning,
      confirmLabel: l.commonContinue,
      cancelLabel: l.keepBooking,
      destructive: false,
    );
    if (!ok) return;
    try {
      await ref
          .read(reservationRepositoryProvider)
          .cancelBooking(reservation.id);
      ref.invalidate(bookingDetailProvider(reservation.id));
      ref.invalidate(bookingsListProvider);
      if (context.mounted) {
        context.push(
          // the booking sheet opens for the same service
          '/services?service_id=${reservation.service.id}',
        );
      }
    } catch (e) {
      if (context.mounted) {
        final message = e is ApiException
            ? e.message
            : context.l10n.couldNotRescheduleBooking;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    }
  }
}
