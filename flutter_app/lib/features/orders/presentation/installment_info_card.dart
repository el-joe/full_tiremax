import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/format.dart';
import '../../../l10n/l10n.dart';
import '../models/order.dart';

/// Installment summary for orders paid in installments (Figma "30 Order
/// Detail"). Renders nothing for other payment methods.
class InstallmentInfoCard extends StatelessWidget {
  const InstallmentInfoCard({super.key, required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final months = order.installment_months;
    if (months == null || months == 0) return const SizedBox.shrink();
    final l = context.l10n;
    Widget kv(String k, String v) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: AppTextStyles.body.copyWith(color: AppColors.gray2)),
          Text(v, style: AppTextStyles.bodyStrong),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.primary, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.primarySubtle,
                  child: Icon(Icons.calendar_month_outlined, size: 18, color: AppColors.onPrimary),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: Text(l.installmentPlanMonths(months), style: AppTextStyles.section)),
              ],
            ),
            kv(l.downPayment, formatIqd(order.down_payment ?? 0)),
            kv(l.monthlyInstallment, formatIqd((order.installment_amount ?? 0).round())),
            if (order.payment_proof_url != null)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => launchUrl(
                    Uri.parse(order.payment_proof_url!),
                    mode: LaunchMode.externalApplication,
                  ),
                  icon: const Icon(Icons.description_outlined, size: 18),
                  label: Text(l.viewPaymentProof),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
