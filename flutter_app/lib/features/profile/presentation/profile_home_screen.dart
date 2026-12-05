import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/locale_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../../auth/providers/auth_provider.dart';
import 'profile_dashboard.dart';

/// Account hub: header card, the website dashboard cards (personal info,
/// recent orders, upcoming booking, favourites) and grouped list tiles.
class ProfileHomeScreen extends ConsumerWidget {
  const ProfileHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customer = ref.watch(customerProvider);
    final locale = ref.watch(localeProvider);
    final l = context.l10n;
    final isAr = locale.languageCode == 'ar';

    Widget section(String title, List<Widget> tiles) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xs,
            AppSpacing.xl,
            AppSpacing.xs,
            AppSpacing.sm,
          ),
          child: Text(
            title,
            style: AppTextStyles.label.copyWith(color: AppColors.gray2),
          ),
        ),
        TileGroup(children: tiles),
      ],
    );

    final name = (customer?.name ?? '').trim();
    return Scaffold(
      backgroundColor: AppColors.page,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _ProfileHeader(
              initials: name.isEmpty
                  ? '?'
                  : name.characters.first.toUpperCase(),
              name: name,
              phone: customer?.phone ?? '',
              email: customer?.email,
              editLabel: l.profileSettings,
              onEdit: () => context.push('/profile/settings'),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gutter,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const ProfileDashboard(),
                  section(l.profileSectionActivity, [
                    GroupTile(
                      icon: Icons.receipt_long_outlined,
                      label: l.profileMyOrders,
                      onTap: () => context.push('/profile/orders'),
                    ),
                    GroupTile(
                      icon: Icons.event_available_outlined,
                      label: l.profileMyBookings,
                      onTap: () => context.push('/profile/reservations'),
                    ),
                    GroupTile(
                      icon: Icons.favorite_border,
                      label: l.favorites,
                      onTap: () => context.push('/favorites'),
                    ),
                    GroupTile(
                      icon: Icons.notifications_none,
                      label: l.notificationsTitle,
                      onTap: () => context.push('/notifications'),
                    ),
                    GroupTile(
                      icon: Icons.local_shipping_outlined,
                      label: l.trackOrder,
                      onTap: () => context.push('/track-order'),
                    ),
                    GroupTile(
                      icon: Icons.compare_arrows_rounded,
                      label: l.compareProfileEntry,
                      onTap: () => context.push('/compare'),
                    ),
                  ]),
                  section(l.profileSectionAccount, [
                    GroupTile(
                      icon: Icons.settings_outlined,
                      label: l.profileSettings,
                      onTap: () => context.push('/profile/settings'),
                    ),
                    GroupTile(
                      icon: Icons.location_on_outlined,
                      label: l.profileAddresses,
                      onTap: () => context.push('/profile/addresses'),
                    ),
                    GroupTile(
                      icon: Icons.language,
                      label: l.profileLanguage,
                      onTap: () => ref
                          .read(localeProvider.notifier)
                          .setLocale(Locale(isAr ? 'en' : 'ar')),
                      trailing: StatusPill(
                        label: isAr
                            ? l.profileLanguageEnglish
                            : l.profileLanguageArabic,
                        color: AppColors.blue,
                      ),
                    ),
                  ]),
                  section(l.profileSectionSupport, [
                    GroupTile(
                      icon: Icons.support_agent_outlined,
                      label: l.contactUs,
                      onTap: () => context.push('/contact'),
                    ),
                    GroupTile(
                      icon: Icons.info_outline,
                      label: l.aboutTireMax,
                      onTap: () => context.push('/about'),
                    ),
                    GroupTile(
                      icon: Icons.privacy_tip_outlined,
                      label: l.profilePrivacyPolicy,
                      onTap: () => context.push('/privacy-policy'),
                    ),
                    GroupTile(
                      icon: Icons.description_outlined,
                      label: l.profileTerms,
                      onTap: () => context.push('/terms'),
                    ),
                  ]),
                  const SizedBox(height: AppSpacing.xl),
                  TileGroup(
                    children: [
                      GroupTile(
                        icon: Icons.logout,
                        label: l.profileLogOut,
                        destructive: true,
                        onTap: () => _confirmLogout(context, ref),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmLogout(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text(
          context.l10n.logoutTitle,
          style: const TextStyle(
            color: AppColors.foregroundLight,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          context.l10n.logoutWarning,
          style: const TextStyle(color: AppColors.gray2),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              context.l10n.logoutCancel,
              style: const TextStyle(color: AppColors.gray2),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) context.go('/');
            },
            child: Text(
              context.l10n.logoutConfirm,
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}

/// Figma Profile header: dark chrome block (rounded bottom corners) with a
/// brand initials avatar, name, phone/email and an edit shortcut.
class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.initials,
    required this.name,
    required this.phone,
    required this.email,
    required this.editLabel,
    required this.onEdit,
  });

  final String initials;
  final String name;
  final String phone;
  final String? email;
  final String editLabel;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        MediaQuery.paddingOf(context).top + AppSpacing.lg,
        AppSpacing.gutter,
        AppSpacing.xl,
      ),
      decoration: const BoxDecoration(
        color: AppColors.chrome,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: Text(
              initials,
              style: AppTextStyles.title.copyWith(color: AppColors.onPrimary),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.title.copyWith(
                    color: AppColors.foregroundDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  phone,
                  textDirection: TextDirection.ltr,
                  style: AppTextStyles.caption,
                ),
                if ((email ?? '').isNotEmpty)
                  Text(
                    email!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textDirection: TextDirection.ltr,
                    style: AppTextStyles.caption,
                  ),
              ],
            ),
          ),
          Material(
            color: Colors.white.withValues(alpha: 0.1),
            shape: const CircleBorder(),
            child: IconButton(
              tooltip: editLabel,
              onPressed: onEdit,
              icon: const Icon(
                Icons.edit_outlined,
                size: 20,
                color: AppColors.foregroundDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
