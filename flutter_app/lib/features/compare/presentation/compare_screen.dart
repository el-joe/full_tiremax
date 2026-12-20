import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/device_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/format.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../../product/models/product.dart';
import '../providers/compare_provider.dart';

/// Web `Comparison` (compare dialog and `/compare`): up to 3 tyres side by
/// side — product, size, load & speed, warranty, unit price, "view".
class CompareScreen extends ConsumerWidget {
  const CompareScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final ids = ref.watch(compareProvider);
    final async = ref.watch(compareProductsProvider);
    final items = async.value ?? const <Product>[];
    const text = TextStyle(fontSize: 16, height: 1.6, color: AppColors.ink);

    return AppScaffold(
      title: l.tmStoreCmpTitle,
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.gutter),
        children: [
          if (ids.isEmpty)
            Text(l.tmStoreCmpEmpty, style: text)
          else if (async.hasError && !async.hasValue)
            SizedBox(
              height: 300,
              child: ErrorState(
                onRetry: () => ref.invalidate(compareProductsProvider),
              ),
            )
          else if (!async.hasValue)
            const SkeletonList(itemCount: 4, shrinkWrap: true)
          else ...[
            TmPanel(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: _table(context, items),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              items.map(productSize).toSet().length > 1
                  ? l.tmStoreCmpMismatch
                  : l.tmStoreCmpMatch,
              style: text,
            ),
            const SizedBox(height: 12),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TmLink(
                label: l.tmStoreCmpClear,
                fontSize: 16,
                onTap: () {
                  ref.read(compareProvider.notifier).clear();
                  context.go('/store');
                },
              ),
            ),
          ],
          const SizedBox(height: 20),
          Center(
            child: TmButton(
              label: l.tmStoreCmpAll,
              style: TmButtonStyle.dark,
              expand: false,
              onPressed: () => context.go('/store'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _table(BuildContext context, List<Product> items) {
    final l = context.l10n;
    const cell = TextStyle(fontSize: 14, height: 1.5, color: AppColors.ink);
    Widget pad(Widget child) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      child: child,
    );
    Widget txt(String s) => Text(s, textAlign: TextAlign.center, style: cell);
    // products without specs show a dash, not an empty cell or "0 months"
    Widget ltr(String s) =>
        Center(child: LtrText(s.isEmpty ? '—' : s, style: cell));
    final rows = <(String, Widget Function(Product))>[
      (l.tmStoreCmpProduct, (p) => txt(p.name)),
      (l.tmStoreCmpSize, (p) => ltr(productSize(p))),
      (
        l.tmStoreCmpRating,
        (p) => ltr(
          '${p.tire_spec?.load_index ?? ''}${p.tire_spec?.speed_rating ?? ''}',
        ),
      ),
      (
        l.tmStoreCmpWarranty,
        (p) {
          final months =
              p.agency_warranty_months + p.manufacturer_warranty_months;
          return txt(months > 0 ? l.tmStoreCmpMonths(months) : '—');
        },
      ),
      (
        l.tmStoreCmpUnitPrice,
        (p) => p.effective_price > 0
            ? txt(formatIqd(p.effective_price))
            : txt(l.tmStoreCmpUnavailable),
      ),
      (
        '',
        (p) => Center(
          child: TmButton(
            label: l.tmStoreCmpView,
            expand: false,
            onPressed: () => context.push('/product/${p.id}'),
          ),
        ),
      ),
    ];
    return Table(
      defaultColumnWidth: const FixedColumnWidth(124),
      columnWidths: const {0: FixedColumnWidth(104)},
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      border: const TableBorder(
        horizontalInside: BorderSide(color: AppColors.border),
      ),
      children: [
        for (final (label, value) in rows)
          TableRow(
            children: [
              pad(
                Text(label, style: cell.copyWith(fontWeight: FontWeight.w700)),
              ),
              for (final p in items) pad(value(p)),
            ],
          ),
      ],
    );
  }
}
