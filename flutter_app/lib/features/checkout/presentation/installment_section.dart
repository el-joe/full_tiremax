import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/format.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../data/checkout_repository.dart';
import '../providers/checkout_flow_provider.dart';

/// Installment plan + down-payment proof (Figma "10 Checkout"; web
/// `InstallmentSection.tsx`).
class InstallmentSection extends ConsumerWidget {
  const InstallmentSection({
    super.key,
    required this.info,
    required this.total,
  });

  final InstallmentInfo info;
  final num total;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final flow = ref.watch(checkoutFlowProvider);
    final notifier = ref.read(checkoutFlowProvider.notifier);
    final months = flow.installmentMonths == 0 && info.months.isNotEmpty
        ? info.months.first
        : flow.installmentMonths;
    final min = (total * info.minDownPercent / 100).ceil();
    final monthly = months == 0
        ? 0
        : (total - flow.downPayment).clamp(0, double.infinity) / months;
    final bankRows = [
      (l.bankName, info.bank['bank_name']),
      (l.accountName, info.bank['account_name']),
      (l.accountNumber, info.bank['account_number']),
      ('IBAN', info.bank['iban']),
    ].where((r) => r.$2 != null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.installmentPlan, style: AppTextStyles.section),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                key: ValueKey('down-$min'),
                label: '${l.downPayment} (${l.minDownPayment(formatIqd(min))})',
                initialValue:
                    '${flow.downPayment == 0 ? min : flow.downPayment}',
                keyboardType: TextInputType.number,
                onChanged: (v) => notifier.setDownPayment(num.tryParse(v) ?? 0),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(l.numberOfMonths, style: AppTextStyles.label),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final m in info.months)
                    AppChip(
                      label: l.monthsCount(m),
                      selected: m == months,
                      onTap: () => notifier.setInstallmentMonths(m),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Column(
                  children: [
                    _row(l.dueToday, formatIqd(flow.downPayment), false),
                    _row(
                      l.monthlyTimes(months),
                      formatIqd(monthly.round()),
                      false,
                    ),
                    _row(l.grandTotal, formatIqd(total), true),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.proofOfDownPayment, style: AppTextStyles.section),
              const SizedBox(height: AppSpacing.sm),
              Text(
                l.transferDownPaymentTo,
                style: AppTextStyles.body.copyWith(color: AppColors.gray2),
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.primarySubtle,
                  border: Border.all(color: AppColors.primary),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: bankRows.isEmpty
                    ? Text(l.bankDetailsUnavailable, style: AppTextStyles.body)
                    : Column(
                        children: [
                          for (final r in bankRows)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    r.$1,
                                    style: AppTextStyles.body.copyWith(
                                      color: AppColors.gray2,
                                    ),
                                  ),
                                  Flexible(
                                    child: SelectableText(
                                      r.$2!,
                                      textDirection: TextDirection.ltr,
                                      style: AppTextStyles.bodyStrong,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
              ),
              const SizedBox(height: AppSpacing.md),
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () async {
                  final f = await ImagePicker().pickImage(
                    source: ImageSource.gallery,
                    imageQuality: 85,
                    maxWidth: 2000,
                  );
                  if (f != null) notifier.setProofPath(f.path);
                },
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  decoration: BoxDecoration(
                    color: AppColors.primarySubtle,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.primary, width: 1.5),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        flow.proofPath == null
                            ? Icons.upload_file_outlined
                            : Icons.check_circle,
                        color: flow.proofPath == null
                            ? AppColors.onPrimary
                            : AppColors.green,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Flexible(
                        child: Text(
                          flow.proofPath == null
                              ? l.uploadProof
                              : flow.proofPath!.split('/').last,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodyStrong,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(String label, String value, bool strong) => Container(
    color: strong ? AppColors.gray4 : AppColors.card,
    padding: const EdgeInsets.all(AppSpacing.lg),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.body),
        Text(value, style: AppTextStyles.bodyStrong),
      ],
    ),
  );
}
