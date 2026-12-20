import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../l10n/l10n.dart';
import 'tm_icon.dart';

/// Web `.panel`: white, radius 17, 1px border, 15px padding. Tappable when
/// [onTap] is set.
class TmPanel extends StatelessWidget {
  const TmPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.panel),
    this.onTap,
    this.margin,
    this.color = AppColors.card,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadii.panel);
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: color,
        borderRadius: radius,
        border: Border.all(color: AppColors.border),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Web `.btn` (yellow), `.btn.dark` (ink), `.btn.ghost` (white outline) and
/// `.waLink` (WhatsApp green pill).
/// [danger] = white with red text (web `.btn.ghost.ac-danger`).
enum TmButtonStyle { primary, dark, outline, danger, whatsapp }

/// The redesign button: radius 10, min height 49, 15/700 label. Full width
/// unless [expand] is false; spinner while [loading]; 60% opacity when
/// disabled ([onPressed] null).
class TmButton extends StatelessWidget {
  const TmButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.style = TmButtonStyle.primary,
    this.icon,
    this.leading,
    this.loading = false,
    this.expand = true,
    this.height = AppSpacing.buttonHeight,
    this.fontSize = 15,
    this.radius,
  });

  final String label;
  final VoidCallback? onPressed;
  final TmButtonStyle style;

  /// Line icon before the label ([TmButtonStyle.whatsapp] adds its own).
  final TmIcons? icon;

  /// Any widget before the label, instead of [icon].
  final Widget? leading;
  final bool loading;
  final bool expand;
  final double height;
  final double fontSize;

  /// Defaults to 10 (30 for the WhatsApp pill).
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final wa = style == TmButtonStyle.whatsapp;
    final (Color bg, Color fg) = switch (style) {
      TmButtonStyle.primary => (AppColors.primary, AppColors.ink),
      TmButtonStyle.dark => (AppColors.ink, Colors.white),
      TmButtonStyle.outline => (Colors.white, AppColors.ink),
      TmButtonStyle.danger => (Colors.white, const Color(0xFFA12918)),
      TmButtonStyle.whatsapp => (AppColors.whatsapp, AppColors.onWhatsapp),
    };
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(
        radius ?? (wa ? 30 : AppRadii.button),
      ),
      side: switch (style) {
        TmButtonStyle.outline => const BorderSide(color: AppColors.inputBorder),
        TmButtonStyle.danger => const BorderSide(color: Color(0xFFE7B8B1)),
        _ => BorderSide.none,
      },
    );
    final lead =
        leading ??
        (wa
            ? const TmIcon(TmIcons.whatsapp, size: 26, color: Colors.white)
            : icon == null
            ? null
            : TmIcon(icon!, size: 22, color: fg));
    final enabled = onPressed != null && !loading;
    return Semantics(
      button: true,
      enabled: enabled,
      child: Opacity(
        opacity: onPressed == null ? 0.6 : 1,
        child: Material(
          color: bg,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: enabled ? onPressed : null,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: height, minWidth: 44),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                // heightFactor: never grow to a bounded parent's full height
                child: Align(
                  heightFactor: 1,
                  widthFactor: expand ? null : 1,
                  child: loading
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: fg,
                          ),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (lead != null) ...[
                              lead,
                              const SizedBox(width: 9),
                            ],
                            Flexible(
                              child: Text(
                                label,
                                maxLines: 2,
                                textAlign: TextAlign.center,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: fg,
                                  fontSize: fontSize,
                                  fontWeight: wa
                                      ? FontWeight.w600
                                      : FontWeight.w700,
                                  height: 1.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Web `.link` / `.hint`: bold text with a 2px yellow underline.
class TmLink extends StatelessWidget {
  const TmLink({
    super.key,
    required this.label,
    required this.onTap,
    this.fontSize = 14,
    this.trailing,
  });

  final String label;
  final VoidCallback? onTap;
  final double fontSize;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 38),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Container(
                padding: const EdgeInsets.only(bottom: 2),
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: AppColors.primary, width: 2),
                  ),
                ),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: fontSize,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 6), trailing!],
          ],
        ),
      ),
    );
  }
}

/// Web `.tag` / `.tag.off`: green "in stock" or red "out of stock" pill with
/// a dot. Pass [label] to reuse the pill for other states.
class TmStockTag extends StatelessWidget {
  const TmStockTag({super.key, required this.inStock, this.label});

  final bool inStock;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final fg = inStock ? AppColors.inStock : AppColors.outOfStock;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 3),
      decoration: BoxDecoration(
        color: inStock ? AppColors.inStockSubtle : AppColors.outOfStockSubtle,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label ??
                (inStock
                    ? context.l10n.tmCardInStock
                    : context.l10n.tmCardOutOfStock),
            style: TextStyle(
              color: fg,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Tyre size / spec text that must stay left-to-right in Arabic
/// (`205/55 R16`, `91V`, phone numbers).
class LtrText extends StatelessWidget {
  const LtrText(this.text, {super.key, this.style, this.maxLines = 1});

  final String text;
  final TextStyle? style;
  final int maxLines;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textDirection: TextDirection.ltr,
    maxLines: maxLines,
    overflow: TextOverflow.ellipsis,
    style: style,
  );
}

/// Web `Modal` as a bottom sheet: white, top radius 17, a title row with a
/// close button, scrollable [child], keyboard and safe-area aware.
/// Returns what the sheet was popped with.
Future<T?> showTmSheet<T>(
  BuildContext context, {
  String? title,
  required Widget child,
}) {
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.panel)),
    ),
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(18, 14, 14, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title ?? '',
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: context.l10n.tmShellClose,
                    child: Material(
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadii.button),
                        side: const BorderSide(color: AppColors.inputBorder),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => Navigator.of(context).pop(),
                        child: const SizedBox(
                          width: 44,
                          height: 44,
                          child: Center(
                            child: TmIcon(
                              TmIcons.close,
                              size: 18,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
                child: child,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
