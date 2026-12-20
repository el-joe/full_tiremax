import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../../services/presentation/tm_page_bits.dart';
import '../../settings/data/public_settings_repository.dart';

/// Web `/about-us`: dark cover (title, text and image from admin → Settings)
/// and the two cards (tyre care → services, batteries → contact).
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final s = ref.watch(publicSettingsProvider).value;
    String? or(String? v) => v == null || v.isEmpty ? null : v;
    final cards = [
      (
        s?.images['service_image_tire'],
        'assets/images/about_hero.webp',
        l.tmPagesAboutCareTitle,
        l.tmPagesAboutCareText,
        '/services',
        l.tmPagesBranchServices,
        TmButtonStyle.primary,
      ),
      (
        s?.images['service_image_battery'],
        'assets/images/battaryInstallationBg.jpg',
        l.tmPagesAboutBatteryTitle,
        l.tmPagesAboutBatteryText,
        '/contact',
        l.tmPagesContactUs,
        TmButtonStyle.outline,
      ),
    ];
    return TmPage(
      title: l.aboutUs,
      children: [
        InfCover(
          label: l.tmPagesBrand,
          title: or(s?.aboutTitle) ?? l.aboutUs,
          desc: or(s?.aboutText) ?? l.tmPagesAboutIntro,
          imageUrl: s?.images['about_image'],
          asset: 'assets/images/tireInstallationBg.jpg',
          action: TmButton(
            label: l.tmPagesShopTires,
            onPressed: () => context.go('/store'),
          ),
        ),
        for (final (img, asset, title, text, href, label, style) in cards)
          TmPanel(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InfImage(url: img, asset: asset, height: 200, radius: 12),
                const SizedBox(height: 12),
                Text(title, style: tmH2),
                const SizedBox(height: 12),
                Text(text, style: tmBody),
                const SizedBox(height: 12),
                TmButton(
                  label: label,
                  style: style,
                  onPressed: () => href == '/services'
                      ? context.go(href)
                      : context.push(href),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
