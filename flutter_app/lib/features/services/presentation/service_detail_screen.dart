import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../../reservation/presentation/booking_sheet.dart';
import '../../store/data/store_repository.dart';
import '../data/services_repository.dart';
import 'tm_page_bits.dart';

/// Web `/services/[slug]`: photo + price + book / WhatsApp, "what does the
/// service include" (long description, FAQs, shop link), video, bottom CTAs.
class ServiceDetailScreen extends ConsumerWidget {
  const ServiceDetailScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final async = ref.watch(serviceDetailProvider(slug));
    final d = async.value;
    if (d == null) {
      return TmPage(
        title: l.tmPagesServicesCrumb,
        children: [
          if (async.hasError)
            ErrorState(
              message: errorMessage(async.error!),
              onRetry: () => ref.invalidate(serviceDetailProvider(slug)),
            )
          else
            const SkeletonList(itemCount: 2, itemHeight: 280, shrinkWrap: true),
        ],
      );
    }
    final s = d.service;
    final branch = ref.watch(mainBranchProvider);
    final body = d.longDescription ?? s.description;
    final group = serviceGroupOf(s);
    final shop = group == 'tires' || group == 'batteries';
    void book() => showBookingSheet(context, s);

    return WaLead(
      text: l.tmPagesServicesLeadOne(s.name),
      child: TmPage(
        title: s.name,
        children: [
          TmPanel(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InfImage(
                  url: s.image_url,
                  asset: serviceFallbackAsset(s),
                  height: 205,
                  radius: 13,
                ),
                const SizedBox(height: 14),
                if (branch != null)
                  Text(
                    branchPlace(branch),
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.muted,
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(s.name, style: tmH1.copyWith(fontSize: 23)),
                ),
                if ((s.description ?? '').isNotEmpty)
                  Text(s.description!, style: tmBody),
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 16),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  decoration: const BoxDecoration(
                    border: Border.symmetric(
                      horizontal: BorderSide(color: Color(0xFFE6E6E6)),
                    ),
                  ),
                  child: ServiceFee(service: s),
                ),
                Row(
                  children: [
                    TmButton(
                      label: l.tmPagesServicesBook,
                      expand: false,
                      fontSize: 14,
                      onPressed: book,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: TmButton(
                        label: l.tmPagesWa,
                        style: TmButtonStyle.whatsapp,
                        fontSize: 14,
                        onPressed: () => showWhatsAppHelp(context),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if ((body ?? '').isNotEmpty ||
              d.faqs.isNotEmpty ||
              d.videoUrl != null)
            TmPanel(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l.tmPagesServicesIncludes,
                    style: tmH2.copyWith(fontSize: 22),
                  ),
                  if ((body ?? '').isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(body!, style: tmBody),
                  ],
                  for (final (i, f) in d.faqs.indexed) ...[
                    const SizedBox(height: 14),
                    const Divider(height: 1, color: Color(0xFFDDDDDD)),
                    Theme(
                      // no extra dividers / tint from ExpansionTile
                      data: Theme.of(context).copyWith(
                        dividerColor: Colors.transparent,
                        splashColor: Colors.transparent,
                      ),
                      child: ExpansionTile(
                        initiallyExpanded: i == 0,
                        tilePadding: EdgeInsets.zero,
                        childrenPadding: EdgeInsets.zero,
                        expandedAlignment: AlignmentDirectional.centerStart,
                        iconColor: AppColors.ink,
                        collapsedIconColor: AppColors.ink,
                        title: Text(
                          f.question,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.ink,
                          ),
                        ),
                        children: [Text(f.answer, style: tmBody)],
                      ),
                    ),
                  ],
                  if (shop) ...[
                    const SizedBox(height: 10),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TmLink(
                        label: group == 'tires'
                            ? l.tmPagesServicesBrowseTires
                            : l.tmPagesServicesBrowseBatteries,
                        // forward arrow: left in Arabic, right in English
                        trailing: const RotatedBox(
                          quarterTurns: 2,
                          child: TmIcon(TmIcons.back, size: 20, mirror: true),
                        ),
                        onTap: () => context.go(
                          '/store',
                          extra: ProductFilters(
                            type: group == 'tires' ? 'tire' : 'battery',
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          if (d.videoUrl != null)
            TmPanel(
              child: VideoTile(
                url: d.videoUrl!,
                poster: d.videoPoster ?? s.image_url,
                asset: serviceFallbackAsset(s),
                label: s.name,
              ),
            ),
          ButtonRow([
            TmButton(label: l.tmPagesServicesBookYours, onPressed: book),
            TmButton(
              label: l.tmPagesServicesAllServices,
              style: TmButtonStyle.outline,
              onPressed: () => context.go('/services'),
            ),
          ]),
        ],
      ),
    );
  }
}

/// Poster with a play button that opens the video.
// shortcut: no in-app player (video_player is not a dependency), the video opens in the device's player/browser; embed one if the client wants inline playback.
class VideoTile extends StatelessWidget {
  const VideoTile({
    super.key,
    required this.url,
    required this.poster,
    required this.asset,
    required this.label,
  });

  final String url;
  final String? poster;
  final String asset;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '${context.l10n.tmPagesVideo}: $label',
    child: InkWell(
      onTap: () =>
          launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
      borderRadius: BorderRadius.circular(14),
      child: Stack(
        alignment: Alignment.center,
        children: [
          InfImage(url: poster, asset: asset, height: 190, radius: 14),
          Container(
            width: 58,
            height: 58,
            decoration: const BoxDecoration(
              color: Color(0xCC0E0E0E),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.play_arrow_rounded,
              color: Colors.white,
              size: 38,
            ),
          ),
        ],
      ),
    ),
  );
}
