import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../features/compare/providers/compare_provider.dart';
import '../../features/notifications/providers/notifications_provider.dart';
import '../../l10n/l10n.dart';
import '../sheets/my_car_sheet.dart';
import 'tm_icon.dart';
import 'tm_widgets.dart';

/// Page scaffold of the redesign: light [AppColors.page] background, the ink
/// [TmAppBar] (back arrow when the route can pop, title, compare / favourites
/// / notifications), SafeArea body. [actions] are placed before the three
/// shared icons. [bottomBar] is typically a [StickyBottomBar].
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    this.title,
    this.body,
    this.actions,
    this.bottomBar,
    this.showAppBar = true,
    this.resizeToAvoidBottomInset = true,
  });

  final String? title;
  final Widget? body;
  final List<Widget>? actions;
  final Widget? bottomBar;
  final bool showAppBar;
  final bool resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.page,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      appBar: showAppBar
          ? TmAppBar(title: title, actions: actions ?? const [])
          : null,
      body: body == null
          ? null
          : SafeArea(top: !showAppBar, bottom: bottomBar == null, child: body!),
      bottomNavigationBar: bottomBar,
    );
  }
}

/// Native app bar of the redesign (ink, 56 high).
///
/// `TmAppBar(home: true)`: logo, yellow "سيارتي" pill (opens the My car
/// sheet), then compare / favourites / notifications.
/// `TmAppBar(title: ...)`: back arrow (when the route can pop), 18/700 title,
/// the same three icons. Use it as `Scaffold.appBar`; [bottom] adds a widget
/// under the bar (e.g. the welcome bar).
class TmAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const TmAppBar({
    super.key,
    this.title,
    this.home = false,
    this.actions = const [],
    this.showIcons = true,
    this.bottom,
  });

  static const double height = 56;

  final String? title;
  final bool home;

  /// Extra widgets before the three shared icons.
  final List<Widget> actions;

  /// False hides compare / favourites / notifications (focused flows).
  final bool showIcons;
  final PreferredSizeWidget? bottom;

  @override
  Size get preferredSize =>
      Size.fromHeight(height + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final canPop = !home && Navigator.of(context).canPop();
    return AppBar(
      backgroundColor: AppColors.chrome,
      foregroundColor: Colors.white,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      toolbarHeight: height,
      automaticallyImplyLeading: false,
      leadingWidth: 52,
      leading: canPop ? const AppBackButton() : null,
      titleSpacing: canPop ? 0 : AppSpacing.gutter,
      title: home
          ? Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Image.asset(
                    'assets/images/logo.jpg',
                    height: 36,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Material(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(AppRadii.button),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => showMyCarSheet(context),
                      child: Container(
                        height: 37,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const TmIcon(
                              TmIcons.car,
                              size: 19,
                              color: AppColors.ink,
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                l.tmShellMyCar,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.ink,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            )
          : (title == null
                ? null
                : Text(
                    title!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  )),
      actions: [
        ...actions,
        if (showIcons) ...[
          _BarIcon(
            icon: TmIcons.compare,
            label: l.tmShellCompare,
            count: ref.watch(compareProvider).length,
            onTap: () => context.push('/compare'),
          ),
          _BarIcon(
            icon: TmIcons.heart,
            label: l.tmShellFavorites,
            onTap: () => context.push('/favorites'),
          ),
          _BarIcon(
            icon: TmIcons.bell,
            label: l.tmShellNotifications,
            count: ref.watch(unreadCountProvider).value ?? 0,
            onTap: () => context.push('/notifications'),
          ),
        ],
        const SizedBox(width: 6),
      ],
      bottom: bottom,
    );
  }
}

/// 24px white app-bar icon in a 44px tap target with an optional count badge.
class _BarIcon extends StatelessWidget {
  const _BarIcon({
    required this.icon,
    required this.label,
    required this.onTap,
    this.count = 0,
  });

  final TmIcons icon;
  final String label;
  final VoidCallback onTap;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkResponse(
        radius: 22,
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 44,
          child: Center(
            child: Badge(
              isLabelVisible: count > 0,
              label: Text(count > 99 ? '99+' : '$count'),
              backgroundColor: AppColors.primary,
              textColor: AppColors.ink,
              child: TmIcon(icon, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}

/// Direction-aware back arrow (points right in RTL) in a 44px tap target.
/// White on the ink app bar; pass [light] on white/image surfaces.
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.onPressed, this.light = false});

  final VoidCallback? onPressed;
  final bool light;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: MaterialLocalizations.of(context).backButtonTooltip,
      child: InkResponse(
        radius: 22,
        onTap: onPressed ?? () => Navigator.of(context).maybePop(),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: TmIcon(
              TmIcons.back,
              mirror: true,
              color: light ? AppColors.ink : Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

/// Large-title collapsing dark app bar for Home/Store scroll views.
class LargeTitleSliverAppBar extends StatelessWidget {
  const LargeTitleSliverAppBar({
    super.key,
    required this.title,
    this.actions,
    this.bottom,
  });

  final String title;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      centerTitle: true,
      backgroundColor: AppColors.chrome,
      foregroundColor: Colors.white,
      scrolledUnderElevation: 0,
      actions: actions,
      bottom: bottom,
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// Section title of the redesign (web `.title h2`): two slanted yellow bars,
/// 22/700 title and an optional underlined action ("عرض الكل").
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;

  /// Localized "See all" text; the action is hidden when null.
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    Widget bar() => Transform(
      transform: Matrix4.skewX(-0.36),
      child: Container(width: 5, height: 18, color: AppColors.primary),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutter,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          // decorative: always leans the same way, like the web
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [bar(), const SizedBox(width: 4), bar()],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
                height: 1.3,
              ),
            ),
          ),
          if (actionLabel != null)
            TmLink(
              label: actionLabel!,
              onTap: onAction,
              // forward arrow: the back arrow turned around
              trailing: const RotatedBox(
                quarterTurns: 2,
                child: TmIcon(
                  TmIcons.back,
                  size: 18,
                  mirror: true,
                  color: AppColors.ink,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Old name of [TmPanel] (same constructor).
typedef AppCard = TmPanel;

/// Bottom bar showing a total ([label] + [value]) and a CTA ([action], usually
/// a [PrimaryButton]). Use as `AppScaffold.bottomBar` on product, cart,
/// checkout and reservation screens. Keyboard/safe-area aware.
class StickyBottomBar extends StatelessWidget {
  const StickyBottomBar({
    super.key,
    this.label,
    this.value,
    required this.action,
  });

  final String? label;
  final Widget? value;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.card,
        boxShadow: [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            14,
            AppSpacing.gutter,
            14,
          ),
          child: Row(
            children: [
              if (label != null || value != null) ...[
                Flexible(
                  flex: 2,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (label != null)
                        Text(
                          label!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption,
                        ),
                      if (value != null)
                        DefaultTextStyle.merge(
                          style: AppTextStyles.price.copyWith(fontSize: 20),
                          child: value!,
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
              ],
              Expanded(flex: 3, child: action),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet body: drag handle, optional title, scrollable [child] and an
/// optional sticky [actionBar]. Show with [showAppBottomSheet].
class BottomSheetScaffold extends StatelessWidget {
  const BottomSheetScaffold({
    super.key,
    this.title,
    required this.child,
    this.actionBar,
  });

  final String? title;
  final Widget child;
  final Widget? actionBar;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppSpacing.sm),
            Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: const Color(0xFFD4D4D8),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            if (title != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  AppSpacing.md,
                  AppSpacing.gutter,
                  AppSpacing.sm,
                ),
                child: Text(
                  title!,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.foregroundLight,
                  ),
                ),
              ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.gutter),
                child: child,
              ),
            ),
            if (actionBar != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  0,
                  AppSpacing.gutter,
                  AppSpacing.md,
                ),
                child: actionBar,
              ),
          ],
        ),
      ),
    );
  }
}

/// Shows [builder]'s content in a rounded, scroll-controlled modal sheet
/// (light theme surface) and returns its result.
Future<T?> showAppBottomSheet<T>(BuildContext context, WidgetBuilder builder) {
  return showModalBottomSheet<T>(
    useRootNavigator: true,
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.panel)),
    ),
    builder: builder,
  );
}
