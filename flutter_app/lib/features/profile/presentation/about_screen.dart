import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../../settings/data/public_settings_repository.dart';

/// Website footer content as a screen (Figma "36 About TireMax"): company
/// description, service center, social links and quick links.
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final s = ref.watch(publicSettingsProvider).value ?? const PublicSettings();
    final socialIcons = {
      'facebook': Icons.facebook,
      'instagram': Icons.camera_alt_outlined,
      'whatsapp': Icons.chat_outlined,
      'tiktok': Icons.music_note_outlined,
      'twitter': Icons.alternate_email,
      'youtube': Icons.play_circle_outline,
    };
    final links = [
      (l.store, '/store', Icons.storefront_outlined),
      (
        l.offers,
        '/store?filter_products_badge=special_offer',
        Icons.local_offer_outlined,
      ),
      (l.navServices, '/services', Icons.build_outlined),
      (l.bookYourAppointmentNow, '/reservation', Icons.event_outlined),
      (l.trackOrder, '/track-order', Icons.local_shipping_outlined),
      (l.profilePrivacyPolicy, '/privacy-policy', Icons.privacy_tip_outlined),
      (l.profileTerms, '/terms', Icons.description_outlined),
    ];
    return AppScaffold(
      title: l.aboutTireMax,
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.gutter),
        children: [
          const Row(
            textDirection: TextDirection.ltr,
            children: [
              Text(
                'TIRE',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: AppColors.foregroundLight,
                ),
              ),
              Text(
                'MAX',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l.footerCompanyDescription,
            style: AppTextStyles.body.copyWith(color: AppColors.gray2),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.serviceCenter, style: AppTextStyles.section),
                const SizedBox(height: AppSpacing.sm),
                _row(
                  Icons.location_on_outlined,
                  s.address.isEmpty ? l.footerAddress : s.address,
                  null,
                ),
                if (s.sitePhone.isNotEmpty)
                  _row(Icons.phone_outlined, s.sitePhone, 'tel:${s.sitePhone}'),
                if (s.siteEmail.isNotEmpty)
                  _row(
                    Icons.mail_outline,
                    s.siteEmail,
                    'mailto:${s.siteEmail}',
                  ),
              ],
            ),
          ),
          if (s.social.isNotEmpty || s.showWhatsapp) ...[
            const SizedBox(height: AppSpacing.md),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.followUs, style: AppTextStyles.section),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.md,
                    children: [
                      for (final e in {
                        ...s.social,
                        if (s.showWhatsapp) 'whatsapp': s.whatsappUrl,
                      }.entries)
                        Semantics(
                          button: true,
                          label: e.key,
                          child: InkResponse(
                            onTap: () => launchUrl(
                              Uri.parse(e.value),
                              mode: LaunchMode.externalApplication,
                            ),
                            child: CircleAvatar(
                              radius: 24,
                              backgroundColor: AppColors.chrome,
                              child: Icon(
                                socialIcons[e.key] ?? Icons.link,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Text(l.quickLinks, style: AppTextStyles.section),
          const SizedBox(height: AppSpacing.sm),
          TileGroup(
            children: [
              for (final k in links)
                GroupTile(
                  icon: k.$3,
                  label: k.$1,
                  onTap: () => context.push(k.$2),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            l.allRightsReserved,
            textAlign: TextAlign.center,
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }

  Widget _row(IconData i, String v, String? url) => InkWell(
    onTap: url == null ? null : () => launchUrl(Uri.parse(url)),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primarySubtle,
            child: Icon(i, size: 18, color: AppColors.onPrimary),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(v, style: AppTextStyles.bodyStrong)),
        ],
      ),
    ),
  );
}
