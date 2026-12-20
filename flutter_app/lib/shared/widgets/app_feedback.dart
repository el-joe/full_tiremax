import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/format.dart';
import '../../l10n/l10n.dart';
import 'app_inputs.dart';
import 'shimmer_box.dart';

/// Price as on the web (`useMoney`): `62,500 د.ع` / `62,500 IQD`, Western
/// digits, bold, with an optional strikethrough [oldPrice]. [inline] puts the
/// old price beside the price (web `.money` row) instead of under it.
class PriceText extends StatelessWidget {
  const PriceText({
    super.key,
    required this.price,
    this.oldPrice,
    this.fontSize = 16,
    this.inline = false,
  });

  final num price;
  final num? oldPrice;
  final double fontSize;
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final children = [
      Text(
        formatIqd(price),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.bodyStrong.copyWith(
          fontSize: fontSize,
          height: 1.3,
        ),
      ),
      if (oldPrice != null)
        Text(
          formatIqd(oldPrice!),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: inline ? 15 : 12,
            color: AppColors.muted,
            decoration: TextDecoration.lineThrough,
          ),
        ),
    ];
    return inline
        ? Wrap(
            spacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: children,
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          );
  }
}

/// Small rounded status label. Pass [color] (text/dot) — background is a 12%
/// tint of it.
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    this.color = AppColors.blue,
    this.background,
  });

  /// Figma `StatusPill` variant for an API order/booking status string.
  factory StatusPill.forStatus(String status, String label, {Key? key}) {
    return switch (status) {
      'pending' || 'rescheduled' => StatusPill(
        key: key,
        label: label,
        color: const Color(0xFFB45309),
        background: const Color(0xFFFEF3C7),
      ),
      'delivered' ||
      'complete' ||
      'completed' ||
      'paid' => StatusPill(key: key, label: label, color: AppColors.green),
      'cancelled' ||
      'canceled' ||
      'failed' => StatusPill(key: key, label: label, color: AppColors.error),
      _ => StatusPill(key: key, label: label),
    };
  }

  final String label;
  final Color color;

  /// Explicit background; defaults to a 12% tint of [color].
  final Color? background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background ?? color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadii.full),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

/// Centered icon + message + optional CTA for empty lists.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    this.icon = Icons.inbox_outlined,
    this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.imageAsset,
  });

  final IconData icon;

  /// Optional illustration shown instead of [icon].
  final String? imageAsset;

  /// Defaults to the localized "Nothing here yet".
  final String? title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return _CenteredState(
      icon: icon,
      title: title ?? context.l10n.emptyStateDefaultTitle,
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
      imageAsset: imageAsset,
    );
  }
}

/// Centered error message with a retry button (localized defaults).
class ErrorState extends StatelessWidget {
  const ErrorState({super.key, this.message, required this.onRetry});

  final String? message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return _CenteredState(
      icon: Icons.error_outline,
      title: message ?? context.l10n.somethingWentWrong,
      actionLabel: context.l10n.commonRetry,
      onAction: onRetry,
    );
  }
}

class _CenteredState extends StatelessWidget {
  const _CenteredState({
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.imageAsset,
  });

  final IconData icon;
  final String? imageAsset;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (imageAsset != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: Image.asset(
                  imageAsset!,
                  width: 160,
                  height: 160,
                  fit: BoxFit.cover,
                ),
              )
            else
              Icon(icon, size: 56, color: AppColors.gray2),
            const SizedBox(height: AppSpacing.lg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.foregroundLight,
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: AppColors.gray2),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                width: 200,
                child: PrimaryButton(label: actionLabel!, onPressed: onAction),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Shimmer skeleton list of [itemCount] rows of [itemHeight]; same size as the
/// real content to avoid layout jank. Use `shrinkWrap` inside other scrolls.
class SkeletonList extends StatelessWidget {
  const SkeletonList({
    super.key,
    this.itemCount = 6,
    this.itemHeight = 88,
    this.shrinkWrap = false,
  });

  final int itemCount;
  final double itemHeight;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      padding: const EdgeInsets.all(AppSpacing.gutter),
      itemCount: itemCount,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (_, _) => ShimmerBox(
        height: itemHeight,
        light: true,
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }
}
