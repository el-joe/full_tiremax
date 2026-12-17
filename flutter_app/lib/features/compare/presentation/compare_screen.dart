import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/format.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../../cart/providers/cart_provider.dart';
import '../../product/models/product.dart';
import '../providers/compare_provider.dart';

/// Side-by-side product comparison (Figma "08 Compare"; web `/compare`).
class CompareScreen extends ConsumerWidget {
  const CompareScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final ids = ref.watch(compareProvider);
    final async = ref.watch(compareProductsProvider);
    return AppScaffold(
      title: l.compareTitle,
      actions: [
        if (ids.isNotEmpty)
          TextButton(
            onPressed: () => ref.read(compareProvider.notifier).clear(),
            child: Text(l.compareClear),
          ),
      ],
      body: ids.isEmpty
          ? EmptyState(
              icon: Icons.compare_arrows_rounded,
              message: l.compareEmpty,
              title: l.compareTitle,
              actionLabel: l.compareBrowse,
              onAction: () => context.go('/store'),
            )
          : async.when(
              loading: () => const SkeletonList(),
              error: (_, _) => ErrorState(
                onRetry: () => ref.invalidate(compareProductsProvider),
              ),
              data: (products) => _Table(products: products),
            ),
    );
  }
}

class _Table extends ConsumerWidget {
  const _Table({required this.products});
  final List<Product> products;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lowest = products.isEmpty
        ? 0
        : products
              .map((p) => p.effective_price)
              .reduce((a, b) => a < b ? a : b);
    final rows = <(String, String Function(Product), bool Function(Product)?)>[
      (l.compareBrand, (p) => p.brand.name, null),
      (l.compareSize, (p) => p.tire_spec?.size_string ?? '-', null),
      (
        l.comparePrice,
        (p) => formatIqd(p.effective_price),
        (p) => products.length > 1 && p.effective_price == lowest,
      ),
      (l.compareLoadIndex, (p) => p.tire_spec?.load_index ?? '-', null),
      (l.compareSpeedRating, (p) => p.tire_spec?.speed_rating ?? '-', null),
      (
        l.noiseLevel,
        (p) =>
            p.tire_spec?.noise_db == null ? '-' : '${p.tire_spec!.noise_db} dB',
        null,
      ),
      (
        l.customerRating,
        (p) => p.rating_avg == null
            ? '-'
            : '★ ${p.rating_avg!.toStringAsFixed(1)}',
        null,
      ),
      (l.compareUsage, (p) => p.tire_spec?.usage_type ?? '-', null),
      (
        l.compareStock,
        (p) => p.in_stock ? l.compareInStock : l.compareOutOfStock,
        null,
      ),
      (
        l.compareWarranty,
        (p) => p.manufacturer_warranty_months > 0
            ? l.monthsCount(p.manufacturer_warranty_months)
            : '-',
        null,
      ),
    ];
    const colW = 150.0;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.gutter),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final p in products)
                    SizedBox(
                      width: colW,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(end: 10),
                        child: AppCard(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            children: [
                              InkWell(
                                onTap: () => context.push('/product/${p.id}'),
                                child: SizedBox(
                                  height: 96,
                                  child: AppNetworkImage(
                                    url: p.images.isNotEmpty
                                        ? p.images.first.url
                                        : p.primary_image,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                p.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: AppTextStyles.label,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              SizedBox(
                                height: 40,
                                child: PrimaryButton(
                                  label: l.commonAddToCart,
                                  onPressed: p.in_stock
                                      ? () async {
                                          final err = await ref
                                              .read(cartProvider.notifier)
                                              .addProduct(p.id, 1);
                                          if (!context.mounted) return;
                                          ScaffoldMessenger.of(context)
                                            ..hideCurrentSnackBar()
                                            ..showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  err ?? l.addedToCart,
                                                ),
                                              ),
                                            );
                                        }
                                      : null,
                                ),
                              ),
                              TextButton(
                                onPressed: () => ref
                                    .read(compareProvider.notifier)
                                    .remove(p.id),
                                child: Text(
                                  l.compareRemove,
                                  style: const TextStyle(
                                    color: AppColors.gray2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Column(
                  children: [
                    for (var i = 0; i < rows.length; i++)
                      Container(
                        color: i.isEven ? AppColors.gray4 : AppColors.card,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              rows[i].$1,
                              style: AppTextStyles.caption.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                for (final p in products)
                                  SizedBox(
                                    width:
                                        colW +
                                        10 -
                                        (p == products.last ? 10 : 0),
                                    child: Text(
                                      rows[i].$2(p),
                                      style: AppTextStyles.bodyStrong.copyWith(
                                        color: rows[i].$3?.call(p) == true
                                            ? AppColors.green
                                            : AppColors.foregroundLight,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
