import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/format.dart';
import '../../l10n/l10n.dart';

/// Label/value row for light summaries.
class SummaryRow extends StatelessWidget {
  const SummaryRow({
    super.key,
    required this.label,
    required this.value,
    this.color,
    this.bold = false,
  });

  final String label;
  final String value;
  final Color? color;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = (bold ? AppTextStyles.price : AppTextStyles.bodyStrong)
        .copyWith(color: color ?? AppColors.foregroundLight);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: bold
                  ? AppTextStyles.bodyStrong
                  : AppTextStyles.body.copyWith(color: AppColors.gray2),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Flexible(
            child: Text(value, textAlign: TextAlign.end, style: style),
          ),
        ],
      ),
    );
  }
}

/// Light subtotal / discount / shipping / total block.
class PriceSummary extends StatelessWidget {
  const PriceSummary({
    super.key,
    required this.subtotal,
    this.discount = 0,
    this.discountPercent,
    this.shippingFee = 0,
    required this.total,
  });

  final num subtotal;
  final num discount;
  final num? discountPercent;
  final num shippingFee;
  final num total;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final pct = discountPercent != null && discountPercent! > 0
        ? ' (${formatNumber(double.parse(discountPercent!.toStringAsFixed(2)))}%)'
        : '';
    return Column(
      children: [
        SummaryRow(label: l.subtotal, value: formatIqd(subtotal)),
        if (discount > 0)
          SummaryRow(
            label: '${l.discount}$pct',
            value: '-${formatIqd(discount)}',
            color: AppColors.green,
          ),
        if (shippingFee > 0)
          SummaryRow(label: l.shippingFee, value: formatIqd(shippingFee)),
        const Divider(height: 16, color: AppColors.gray),
        SummaryRow(label: l.grandTotal, value: formatIqd(total), bold: true),
      ],
    );
  }
}

/// Animated success check used on confirmation screens.
class SuccessCheck extends StatelessWidget {
  const SuccessCheck({super.key, this.size = 88});

  final double size;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 500),
      curve: Curves.elasticOut,
      builder: (context, t, child) =>
          Transform.scale(scale: t.clamp(0.0, 1.2), child: child),
      // Soft halo ring around the solid check (2026 design).
      child: Container(
        width: size * 1.45,
        height: size * 1.45,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: AppColors.successSubtle,
          shape: BoxShape.circle,
        ),
        child: Container(
          width: size,
          height: size,
          decoration: const BoxDecoration(
            color: AppColors.green,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.check_rounded,
            color: Colors.white,
            size: size * 0.55,
          ),
        ),
      ),
    );
  }
}

/// Reference number pill with a copy-to-clipboard button.
class CopyReference extends StatelessWidget {
  const CopyReference({
    super.key,
    required this.label,
    required this.reference,
  });

  final String label;
  final String reference;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.chrome,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 12, color: AppColors.gray5),
                ),
                const SizedBox(height: 2),
                Text(
                  reference,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          Material(
            color: AppColors.cardDark,
            shape: const CircleBorder(),
            child: IconButton(
              tooltip: context.l10n.copyReference,
              constraints: const BoxConstraints.tightFor(
                width: AppSpacing.minTap,
                height: AppSpacing.minTap,
              ),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: reference));
                HapticFeedback.selectionClick();
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(content: Text(context.l10n.referenceCopied)),
                  );
              },
              icon: const Icon(
                Icons.copy_rounded,
                size: 18,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Icon + label + value line for detail cards.
class InfoLine extends StatelessWidget {
  const InfoLine({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.gray4,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 17, color: AppColors.foregroundLight),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 12, color: AppColors.gray2),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.foregroundLight,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Figma radio card (address / payment / branch / service options): optional
/// 44px rounded icon well at the start, content, and a radio at the end.
/// Selected = 2px brand border on a warm tint, yellow icon well.
class SelectableCard extends StatelessWidget {
  const SelectableCard({
    super.key,
    required this.selected,
    required this.onTap,
    required this.child,
    this.leadingIcon,
  });

  final bool selected;
  final VoidCallback? onTap;
  final Widget child;
  final IconData? leadingIcon;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);
    return Semantics(
      selected: selected,
      button: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFFBF0) : AppColors.card,
          borderRadius: radius,
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.gray,
            width: selected ? 2 : 1,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.all(selected ? 15 : AppSpacing.lg),
              child: Row(
                children: [
                  if (leadingIcon != null) ...[
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: selected ? AppColors.primary : AppColors.gray4,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        leadingIcon,
                        size: 22,
                        color: AppColors.onPrimary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                  ],
                  Expanded(child: child),
                  const SizedBox(width: AppSpacing.md),
                  _Radio(selected: selected),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Radio extends StatelessWidget {
  const _Radio({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.card,
        border: Border.all(
          color: selected ? AppColors.primary : const Color(0xFFD4D4D8),
          width: selected ? 6 : 1.5,
        ),
      ),
    );
  }
}
