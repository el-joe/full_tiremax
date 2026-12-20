import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_spacing.dart';
import 'app_layout.dart';
import 'tm_widgets.dart';

/// Single grouped-list row (icon, label, optional trailing, chevron).
class GroupTile extends StatelessWidget {
  const GroupTile({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
    this.trailing,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? AppColors.error : AppColors.foregroundLight;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 60),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: destructive
                      ? AppColors.error.withValues(alpha: 0.1)
                      : AppColors.gray4,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.bodyStrong.copyWith(color: color),
                ),
              ),
              ?trailing,
              if (onTap != null && trailing == null)
                Icon(
                  Directionality.of(context) == TextDirection.rtl
                      ? Icons.chevron_left_rounded
                      : Icons.chevron_right_rounded,
                  size: 20,
                  color: AppColors.gray2,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// White rounded card holding [GroupTile]s separated by hairlines.
class TileGroup extends StatelessWidget {
  const TileGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const Divider(height: 1, color: AppColors.gray),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

/// "Are you sure" sheet (web account `Confirm`); true when confirmed. A
/// [destructive] action keeps "no" as the yellow button.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  required String cancelLabel,
  bool destructive = true,
}) async {
  final result = await showTmSheet<bool>(
    context,
    title: title,
    child: Builder(
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(message, style: const TextStyle(fontSize: 16, height: 1.9)),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TmButton(
                    label: cancelLabel,
                    style: destructive
                        ? TmButtonStyle.primary
                        : TmButtonStyle.outline,
                    onPressed: () => Navigator.pop(context, false),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: TmButton(
                    label: confirmLabel,
                    style: destructive
                        ? TmButtonStyle.danger
                        : TmButtonStyle.primary,
                    onPressed: () => Navigator.pop(context, true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  return result ?? false;
}

/// Compact previous / "page x of y" / next pager.
class PagerBar extends StatelessWidget {
  const PagerBar({
    super.key,
    required this.current,
    required this.last,
    required this.onPage,
  });

  final int current;
  final int last;
  final ValueChanged<int> onPage;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          constraints: const BoxConstraints(
            minWidth: AppSpacing.minTap,
            minHeight: AppSpacing.minTap,
          ),
          onPressed: current > 1 ? () => onPage(current - 1) : null,
          icon: Icon(rtl ? Icons.chevron_right : Icons.chevron_left),
        ),
        Text(
          '$current / $last',
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.foregroundLight,
          ),
        ),
        IconButton(
          constraints: const BoxConstraints(
            minWidth: AppSpacing.minTap,
            minHeight: AppSpacing.minTap,
          ),
          onPressed: current < last ? () => onPage(current + 1) : null,
          icon: Icon(rtl ? Icons.chevron_left : Icons.chevron_right),
        ),
      ],
    );
  }
}
