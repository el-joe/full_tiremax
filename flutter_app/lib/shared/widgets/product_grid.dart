import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../features/product/models/product.dart';
import 'product_card.dart';

/// Approximate height of a [ProductCard] (for skeletons and fixed-height
/// rows); the card itself sizes to its content. [width] is unused since the
/// redesign's cards are full-width rows.
double productCardExtent(BuildContext context, double width) =>
    150 + 140 * MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 2.0);

/// Lazy product list for a `CustomScrollView`: one full-width [ProductCard]
/// per row with a 13px gap (web `.grid` on phones). Wrap in `SliverPadding`
/// for the page gutter.
class SliverProductGrid extends StatelessWidget {
  const SliverProductGrid({super.key, required this.products, this.gap = 13});

  final List<Product> products;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return SliverList.separated(
      itemCount: products.length,
      separatorBuilder: (_, _) => SizedBox(height: gap),
      itemBuilder: (_, i) => ProductCard(product: products[i]),
    );
  }
}

/// Non-scrolling product list (for use inside a ListView/Column). Prefer
/// [SliverProductGrid] in scroll views.
class ProductGrid extends StatelessWidget {
  const ProductGrid({super.key, required this.products, this.rowGap = 13});

  final List<Product> products;
  final double rowGap;

  @override
  Widget build(BuildContext context) {
    final gap = rowGap > 24 ? AppSpacing.md : rowGap;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, p) in products.indexed) ...[
          if (i > 0) SizedBox(height: gap),
          ProductCard(product: p),
        ],
      ],
    );
  }
}
