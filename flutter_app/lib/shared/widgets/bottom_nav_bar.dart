import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../features/cart/providers/cart_provider.dart';
import '../../l10n/l10n.dart';
import 'tm_icon.dart';

/// Bottom tab bar of the redesign: white, 1px top border, five tabs
/// (start→end) Home, Store, Services, Cart (count badge), Account. The active
/// tab is ink 700 with a 34×3 yellow indicator at the top edge.
/// Sub-routes keep their parent tab highlighted (see [indexForLocation]).
class BottomNavBar extends ConsumerWidget {
  const BottomNavBar({super.key});

  /// Routes that show the bar; flows (product, checkout, booking,
  /// confirmations) hide it.
  static bool showsOn(String location) =>
      !(location.startsWith('/product/') ||
          location.startsWith('/checkout') ||
          location.startsWith('/order-confirmation') ||
          location.startsWith('/reservation'));

  /// Index of the tab owning [location], or -1 when none does.
  static int indexForLocation(String location) {
    if (location == '/') return 0;
    if (location.startsWith('/store') ||
        location.startsWith('/product') ||
        location.startsWith('/offers') ||
        location.startsWith('/compare')) {
      return 1;
    }
    if (location.startsWith('/services') ||
        location.startsWith('/reservation')) {
      return 2;
    }
    if (location.startsWith('/cart') ||
        location.startsWith('/checkout') ||
        location.startsWith('/order-confirmation')) {
      return 3;
    }
    if (location.startsWith('/profile')) return 4;
    return -1;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final tabs = [
      (TmIcons.home, l.navHome, '/'),
      (TmIcons.store, l.navStore, '/store'),
      (TmIcons.wrench, l.navServices, '/services'),
      (TmIcons.cart, l.cartTitle, '/cart'),
      (TmIcons.user, l.tmShellAccount, '/profile'),
    ];
    final current = indexForLocation(GoRouterState.of(context).uri.path);
    final cartCount = ref.watch(cartItemCountProvider);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.card,
        border: Border(top: BorderSide(color: AppColors.navBorder)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: [
              for (final (i, (icon, label, path)) in tabs.indexed)
                Expanded(
                  child: _NavItem(
                    icon: icon,
                    label: label,
                    active: i == current,
                    badgeCount: path == '/cart' ? cartCount : 0,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      context.go(path);
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
    this.badgeCount = 0,
  });

  final TmIcons icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.ink : AppColors.muted;
    return Semantics(
      button: true,
      selected: active,
      label: label,
      child: InkWell(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              width: 34,
              height: 3,
              color: active ? AppColors.primary : Colors.transparent,
            ),
            const Spacer(),
            Badge(
              isLabelVisible: badgeCount > 0,
              label: Text(badgeCount > 99 ? '99+' : '$badgeCount'),
              backgroundColor: AppColors.primary,
              textColor: AppColors.ink,
              child: TmIcon(icon, color: color),
            ),
            const SizedBox(height: 3),
            ExcludeSemantics(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  color: color,
                  fontSize: 11.5,
                  height: 1.3,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
