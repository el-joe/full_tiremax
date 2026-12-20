import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../../reservation/data/reservation_repository.dart';
import '../../reservation/presentation/booking_sheet.dart';
import '../data/services_repository.dart';
import '../models/service.dart';
import 'tm_page_bits.dart';

/// Services tab = the web `/services` page: title, branch + today's hours,
/// WhatsApp, category tabs and the service cards. [bookId] (old
/// `/reservation?service_id=` links) opens the booking sheet right away.
class ServicesScreen extends ConsumerStatefulWidget {
  const ServicesScreen({super.key, this.bookId});

  final int? bookId;

  @override
  ConsumerState<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends ConsumerState<ServicesScreen> {
  String _group = 'all';
  bool _opened = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final async = ref.watch(servicesProvider);
    final branch = ref.watch(mainBranchProvider);
    final hours = branch == null ? null : todayHours(branch);
    final services = async.value ?? const <Service>[];

    if (!_opened && widget.bookId != null && services.isNotEmpty) {
      _opened = true;
      final s = services.where((s) => s.id == widget.bookId).firstOrNull;
      if (s != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) showBookingSheet(context, s);
        });
      }
    }

    final shown = services
        .where((s) => _group == 'all' || serviceGroupOf(s) == _group)
        .toList();
    String tab(String g) => switch (g) {
      'tires' => l.tmPagesServicesTires,
      'batteries' => l.tmPagesServicesBatteries,
      'check' => l.tmPagesServicesCheck,
      _ => l.tmPagesServicesAll,
    };

    return WaLead(
      text: l.tmPagesServicesLead,
      child: TmPage(
        title: l.tmPagesServicesCrumb,
        gap: 14,
        onRefresh: () {
          ref.invalidate(reservationBranchesProvider);
          return ref.refresh(servicesProvider.future);
        },
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.tmPagesServicesTitle, style: tmH1.copyWith(fontSize: 26)),
              if (branch != null) ...[
                const SizedBox(height: 7),
                Text(
                  '${branchPlace(branch)}   |   ${hours == null ? l.tmPagesServicesClosedToday : l.tmPagesServicesToday(hours.$1, hours.$2)}',
                  style: tmMuted,
                ),
              ],
              const SizedBox(height: 9),
              WaButton(label: l.tmPagesWa),
            ],
          ),
          if (async.isLoading && services.isEmpty)
            const SkeletonList(itemCount: 3, itemHeight: 300, shrinkWrap: true)
          else if (async.hasError && services.isEmpty)
            ErrorState(
              message: errorMessage(async.error!),
              onRetry: () => ref.invalidate(servicesProvider),
            )
          else if (services.isEmpty)
            TmPanel(
              child: Text(
                l.tmPagesServicesEmpty,
                style: tmBody,
                textAlign: TextAlign.center,
              ),
            )
          else ...[
            AcChips(
              items: [
                for (final g in ['all', ...serviceGroups]) (g, tab(g)),
              ],
              value: _group,
              onChanged: (g) => setState(() => _group = g),
            ),
            if (shown.isEmpty)
              TmPanel(
                child: Text(
                  l.tmPagesServicesEmptyGroup,
                  style: tmBody,
                  textAlign: TextAlign.center,
                ),
              ),
            for (final s in shown) _ServiceCard(service: s),
          ],
        ],
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.service});

  final Service service;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = service;
    void details() => context.push('/services/${s.slug}');
    return TmPanel(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              button: true,
              label: l.tmPagesServicesDetailsOf(s.name),
              child: InkWell(
                onTap: details,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    InfImage(
                      url: s.image_url,
                      asset: serviceFallbackAsset(s),
                      height: 170,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 6),
                      child: Text(s.name, style: tmH2),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if ((s.description ?? '').isNotEmpty) ...[
                    Text(s.description!, style: tmMuted),
                    const SizedBox(height: 11),
                  ],
                  ServiceFee(service: s),
                  const SizedBox(height: 11),
                  ButtonRow([
                    TmButton(
                      label: l.tmPagesServicesBook,
                      onPressed: () => showBookingSheet(context, s),
                    ),
                    TmButton(
                      label: l.tmPagesServicesDetails,
                      style: TmButtonStyle.outline,
                      onPressed: details,
                    ),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
