import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../data/checkout_repository.dart';
import 'checkout_widgets.dart';
import '../providers/checkout_flow_provider.dart';

/// Instalment plan + bank account + down-payment proof (web `Checkout.tsx`,
/// `installment-plan` block), inside the checkout payment panel.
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
    // untouched field = the minimum, as the checkout sends it
    final down = flow.downPayment == 0 ? min : flow.downPayment;
    final monthly = months == 0
        ? 0
        : (total - down).clamp(0, double.infinity) / months;
    final bankRows = [
      (l.bankName, info.bank['bank_name']),
      (l.accountName, info.bank['account_name']),
      (l.accountNumber, info.bank['account_number']),
      ('IBAN', info.bank['iban']),
    ].where((r) => r.$2 != null);

    const gap = SizedBox(height: 10);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        gap,
        Directionality(
          textDirection: TextDirection.ltr,
          child: AppTextField(
            key: ValueKey('down-$min'),
            label:
                '${l.downPayment} (${l.tmCheckoutInstMin(info.minDownPercent)}: ${formatIqd(min)})',
            initialValue: '$down',
            keyboardType: TextInputType.number,
            onChanged: (v) => notifier.setDownPayment(num.tryParse(v) ?? 0),
          ),
        ),
        gap,
        Text(
          l.numberOfMonths,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final m in info.months)
              // web `.tm-selected`: pale yellow with a yellow border and a tick
              Semantics(
                button: true,
                selected: m == months,
                child: InkWell(
                  onTap: () => notifier.setInstallmentMonths(m),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 46),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: m == months
                          ? const Color(0xFFFFF6D9)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: m == months
                            ? AppColors.primary
                            : const Color(0xFFD2D2D2),
                        width: m == months ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (m == months) ...[
                          const TmIcon(TmIcons.check, size: 16),
                          const SizedBox(width: 6),
                        ],
                        Text(
                          l.monthsCount(m),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        gap,
        FlowRow(
          '$months × ${l.tmCheckoutInstMonthly}',
          formatIqd(monthly.round()),
        ),
        gap,
        Text(
          l.tmCheckoutInstTransfer(formatNumber(down.round())),
          style: tmSmall,
        ),
        gap,
        FlowBank(
          rows: [for (final r in bankRows) (r.$1, r.$2!)],
          footer: [
            if (bankRows.isEmpty)
              Text(l.bankDetailsUnavailable, style: tmSmall),
          ],
        ),
        gap,
        Text(
          l.proofOfDownPayment,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 5),
        TmButton(
          label: flow.proofPath?.split('/').last ?? l.uploadProof,
          style: TmButtonStyle.outline,
          fontSize: 14,
          icon: flow.proofPath == null ? null : TmIcons.check,
          onPressed: () async {
            final f = await ImagePicker().pickImage(
              source: ImageSource.gallery,
              imageQuality: 85,
              maxWidth: 2000,
            );
            if (f != null) notifier.setProofPath(f.path);
          },
        ),
      ],
    );
  }
}
