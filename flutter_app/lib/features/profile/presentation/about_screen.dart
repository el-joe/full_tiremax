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
          _AboutHero(
            title: s.aboutTitle.isEmpty ? l.aboutUsTitle : s.aboutTitle,
          ),
          const SizedBox(height: AppSpacing.lg),
          if (s.aboutText.isNotEmpty) ...[
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.aboutStoryTitle, style: AppTextStyles.title),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    s.aboutText,
                    style: AppTextStyles.body.copyWith(height: 1.9),
                  ),
                  if (s.images['about_image'] case final img?) ...[
                    const SizedBox(height: AppSpacing.md),
                    AppNetworkImage(
                      url: img,
                      height: 200,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ] else ...[
            Text(
              l.footerCompanyDescription,
              style: AppTextStyles.body.copyWith(color: AppColors.gray2),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
          const _Stats(),
          const SizedBox(height: AppSpacing.lg),
          for (final v in [
            (
              Icons.track_changes_rounded,
              l.aboutVisionTitle,
              l.aboutVisionText,
            ),
            (
              Icons.verified_user_outlined,
              l.aboutQualityTitle,
              l.aboutQualityText,
            ),
            (
              Icons.build_circle_outlined,
              l.aboutExpertsTitle,
              l.aboutExpertsText,
            ),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: AppCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(v.$1, color: AppColors.onPrimary),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(v.$2, style: AppTextStyles.section),
                          const SizedBox(height: 4),
                          Text(v.$3, style: AppTextStyles.body),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l.aboutCtaTitle,
                  style: AppTextStyles.title.copyWith(
                    color: AppColors.onPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.chrome,
                          foregroundColor: Colors.white,
                          shape: const StadiumBorder(),
                          minimumSize: const Size.fromHeight(48),
                        ),
                        onPressed: () => context.go('/store'),
                        child: Text(l.aboutShop),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.foregroundLight,
                          shape: const StadiumBorder(),
                          minimumSize: const Size.fromHeight(48),
                        ),
                        onPressed: () => context.push('/reservation'),
                        child: Text(l.aboutBook),
                      ),
                    ),
                  ],
                ),
              ],
            ),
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

/// Web about-us hero: photo with a dark gradient, title and tagline.
class _AboutHero extends StatelessWidget {
  const _AboutHero({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: 240,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset('assets/images/about_hero.webp', fit: BoxFit.cover),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Color(0xF20E0E0E), Color(0x590E0E0E)],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.display.copyWith(
                      color: AppColors.primary,
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    context.l10n.aboutTagline,
                    style: AppTextStyles.bodyStrong.copyWith(
                      color: Colors.white,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final stats = [
      ('+10', l.aboutStatYears),
      ('+25', l.aboutStatBrands),
      ('+50K', l.aboutStatCustomers),
      ('18', l.aboutStatGovernorates),
    ];
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: AppSpacing.md,
      crossAxisSpacing: AppSpacing.md,
      childAspectRatio: 1.8,
      children: [
        for (final st in stats)
          Container(
            decoration: BoxDecoration(
              color: AppColors.cardDark,
              borderRadius: BorderRadius.circular(20),
            ),
            alignment: Alignment.center,
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  st.$1,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  st.$2,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: AppTextStyles.caption.copyWith(
                    color: const Color(0xFFD4D4D8),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
