import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/locale_provider.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../../auth/presentation/auth_sheet.dart';
import '../../auth/providers/auth_provider.dart';
import '../../services/presentation/tm_page_bits.dart';

/// Account tab = web `/profile` (`Account.tsx`): the guest / customer panel
/// (sign-in or sign-out), then the account navigation and the web menu links
/// that are not tabs.
class ProfileHomeScreen extends ConsumerWidget {
  const ProfileHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final isLogged = ref.watch(isLoggedInProvider);
    final customer = ref.watch(customerProvider);
    final isAr = ref.watch(localeProvider).languageCode == 'ar';
    GroupTile tile(IconData icon, String label, String path) =>
        GroupTile(icon: icon, label: label, onTap: () => context.push(path));

    Future<void> logout() async {
      final yes = await showConfirmDialog(
        context,
        title: l.logoutTitle,
        message: l.logoutWarning,
        confirmLabel: l.logoutConfirm,
        cancelLabel: l.logoutCancel,
      );
      if (!yes) return;
      await ref.read(authProvider.notifier).logout();
      if (context.mounted) context.go('/');
    }

    return TmPage(
      title: l.tmPagesAccountTitle,
      children: [
        TmPanel(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              Text(
                isLogged ? (customer?.name ?? '') : l.tmPagesAccountGuestTitle,
                style: tmH2,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              if (!isLogged)
                Text(
                  l.tmPagesAccountGuestText,
                  style: tmBody,
                  textAlign: TextAlign.center,
                )
              else if ((customer?.phone ?? '').isNotEmpty)
                LtrText(customer!.phone, style: tmBody),
              const SizedBox(height: 14),
              ButtonRow([
                TmButton(
                  label: l.tmPagesAccountProducts,
                  onPressed: () => context.go('/store'),
                ),
                TmButton(
                  label: isLogged
                      ? l.tmPagesAccountLogout
                      : l.tmPagesAccountLogin,
                  style: TmButtonStyle.outline,
                  onPressed: isLogged ? logout : () => showAuthSheet(context),
                ),
              ]),
            ],
          ),
        ),
        // prototype order: favourites, alerts, my car, orders; the account-only pages follow
        TileGroup(
          children: [
            tile(Icons.favorite_border, l.tmAccountFavorites, '/favorites'),
            tile(Icons.notifications_none, l.tmAccountAlerts, '/notifications'),
            GroupTile(
              icon: Icons.directions_car_outlined,
              label: l.tmAccountMyCar,
              onTap: () => showMyCarSheet(context),
            ),
            if (isLogged) ...[
              tile(
                Icons.receipt_long_outlined,
                l.tmPagesAccountOrders,
                '/profile/orders',
              ),
              tile(
                Icons.event_available_outlined,
                l.tmPagesAccountBookings,
                '/profile/reservations',
              ),
              tile(
                Icons.location_on_outlined,
                l.tmPagesAccountAddresses,
                '/profile/addresses',
              ),
              tile(
                Icons.settings_outlined,
                l.tmPagesAccountSettings,
                '/profile/settings',
              ),
            ] else
              tile(
                Icons.receipt_long_outlined,
                l.tmPagesAccountOrders,
                '/track-order',
              ),
          ],
        ),
        // web header menu entries that are not tabs
        TileGroup(
          children: [
            tile(Icons.local_offer_outlined, l.tmAccountOffers, '/offers'),
            tile(Icons.compare_arrows_rounded, l.tmAccountCompare, '/compare'),
            tile(Icons.menu_book_outlined, l.tmAccountArticles, '/articles'),
            tile(Icons.info_outline, l.tmAccountAbout, '/about'),
            tile(
              Icons.support_agent_outlined,
              l.tmAccountContactUs,
              '/contact',
            ),
            if (isLogged)
              tile(
                Icons.local_shipping_outlined,
                l.tmAccountTrack,
                '/track-order',
              ),
            tile(
              Icons.privacy_tip_outlined,
              l.tmAccountPrivacy,
              '/privacy-policy',
            ),
            tile(Icons.description_outlined, l.tmAccountTerms, '/terms'),
            GroupTile(
              icon: Icons.language,
              // the label is the language you switch to
              label: l.tmAccountLanguage,
              onTap: () => ref
                  .read(localeProvider.notifier)
                  .setLocale(Locale(isAr ? 'en' : 'ar')),
            ),
            if (isLogged)
              GroupTile(
                icon: Icons.logout,
                label: l.tmPagesAccountLogout,
                destructive: true,
                onTap: logout,
              ),
          ],
        ),
        const TmRecent(gutter: 0),
      ],
    );
  }
}
