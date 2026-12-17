import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/protected_action.dart';
import '../../features/cart/providers/cart_provider.dart';
import '../../features/compare/providers/compare_provider.dart';
import '../../features/favorites/providers/favorites_provider.dart';
import '../../features/product/models/product.dart';
import '../../l10n/l10n.dart';
import 'app_feedback.dart';
import 'shimmer_box.dart';

const double _promoHeight = 24;

/// Default Hero tag for a product's main image (card -> detail gallery).
Object productHeroTag(int id) => 'product-image-$id';

/// Mobile product card: 1:1 white image well with a 36px circular favorite
/// button (top-start) and discount pill + badge (top-end), then small-caps
/// brand, 2-line name, spec line, rating, bold price (+ strikethrough old
/// price) and a 40px circular yellow add-to-cart button. The whole card is
/// tappable. Adding to cart gives haptic feedback and a snackbar with a
/// "View cart" action.
///
/// Height must be bounded by the parent: use [ProductGrid] /
/// [SliverProductGrid] (see `productCardExtent`) or give it a fixed height.
/// Pass [heroTag] to enable a Hero transition on the image.
class ProductCard extends ConsumerWidget {
  const ProductCard({super.key, required this.product, this.heroTag});

  final Product product;
  final Object? heroTag;

  int? get _discountPercent {
    if (!product.has_discount || product.price <= 0) return null;
    final p = ((product.price - product.effective_price) / product.price * 100)
        .round();
    return p > 0 ? p : null;
  }

  String? get _spec =>
      product.tire_spec?.size_string ??
      product.battery_spec?.battery_type ??
      product.category?.name;

  Future<void> _addToCart(BuildContext context, WidgetRef ref) async {
    HapticFeedback.lightImpact();
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final router = GoRouter.maybeOf(context);
    final error = await ref
        .read(cartProvider.notifier)
        .addProduct(product.id, 1);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          persist: false,
          content: Text(error ?? l10n.addedToCart),
          action: error == null && router != null
              ? SnackBarAction(
                  label: l10n.viewCart,
                  onPressed: () => router.push('/cart'),
                )
              : null,
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFavorited = ref.watch(favoritesProvider).contains(product.id);
    final l10n = context.l10n;
    final image = product.images.isNotEmpty
        ? product.images.first.url
        : product.primary_image;
    final discount = _discountPercent;
    final spec = _spec;

    Widget img = AppNetworkImage(url: image, fit: BoxFit.cover);
    img = Hero(tag: heroTag ?? productHeroTag(product.id), child: img);

    // admin → Products: per-product strips, empty = hidden
    final promoRed = product.promo_red?.trim() ?? '';
    final promoYellow = product.promo_yellow?.trim() ?? '';
    final isTire = product.tire_spec != null || product.type == 'tire';
    final chips = [
      if ((spec ?? '').isNotEmpty) spec!,
      if (product.manufacture_year > 0) '${product.manufacture_year}',
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadii.xxl),
        border: Border.all(color: AppColors.gray),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadii.xxl),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/product/${product.id}'),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: kProductImageAspect,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadii.xl),
                    child: ColoredBox(
                      color: const Color(0xFFFAFAFA),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.sm),
                              child: img,
                            ),
                          ),
                          PositionedDirectional(
                            top: 0,
                            end: 0,
                            child: _FavoriteButton(
                              isFavorited: isFavorited,
                              label: isFavorited
                                  ? l10n.removeFromFavoritesLabel
                                  : l10n.addToFavoritesLabel,
                              onTap: () => requireAuth(
                                context,
                                ref,
                                () => ref
                                    .read(favoritesProvider.notifier)
                                    .toggle(product.id),
                              ),
                            ),
                          ),
                          PositionedDirectional(
                            top: 40,
                            end: 0,
                            child: _CompareButton(
                              active: ref
                                  .watch(compareProvider)
                                  .contains(product.id),
                              label: l10n.compareAdd,
                              onTap: () {
                                final ok = ref
                                    .read(compareProvider.notifier)
                                    .toggle(product.id);
                                if (!ok) {
                                  ScaffoldMessenger.of(context)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(
                                      SnackBar(content: Text(l10n.compareFull)),
                                    );
                                }
                              },
                            ),
                          ),
                          PositionedDirectional(
                            top: 0,
                            start: 0,
                            end: 52,
                            child: Align(
                              alignment: AlignmentDirectional.topStart,
                              child: _BrandTag(name: product.brand.name),
                            ),
                          ),
                          if (promoRed.isNotEmpty)
                            Positioned(
                              bottom: 0,
                              left: 0,
                              right: 0,
                              child: Container(
                                height: _promoHeight,
                                alignment: Alignment.center,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                color: const Color(0xFFD32F2F),
                                child: Text(
                                  promoRed,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    height: 1.2,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          PositionedDirectional(
                            bottom: promoRed.isEmpty ? 8 : _promoHeight + 6,
                            start: 8,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (product.badges.isNotEmpty) ...[
                                  ProductBadge(content: product.badges.first),
                                  if (discount != null)
                                    const SizedBox(height: 4),
                                ],
                                if (discount != null)
                                  _DiscountPill(percent: discount),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.label.copyWith(height: 1.35),
                        ),
                        const SizedBox(height: 6),
                        if (chips.isNotEmpty)
                          Row(
                            children: [
                              for (final c in chips)
                                Flexible(child: _SpecChip(label: c)),
                            ],
                          ),
                        if (promoYellow.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          _FreeInstallTag(label: promoYellow, promo: true),
                        ] else if (isTire) ...[
                          const SizedBox(height: 6),
                          _FreeInstallTag(label: l10n.freeInstallation),
                        ],
                        const Spacer(),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: AlignmentDirectional.bottomStart,
                                child: PriceText(
                                  price: product.effective_price,
                                  oldPrice: product.has_discount
                                      ? product.price
                                      : null,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            Semantics(
                              button: true,
                              enabled: product.in_stock,
                              label: product.in_stock
                                  ? l10n.commonAddToCart
                                  : l10n.compareOutOfStock,
                              child: InkResponse(
                                radius: 22,
                                onTap: product.in_stock
                                    ? () => _addToCart(context, ref)
                                    : null,
                                child: SizedBox(
                                  width: 44,
                                  height: 44,
                                  child: Center(
                                    child: Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: product.in_stock
                                            ? AppColors.primary
                                            : AppColors.gray,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        product.in_stock
                                            ? Icons.add_rounded
                                            : Icons
                                                  .remove_shopping_cart_outlined,
                                        size: product.in_stock ? 22 : 18,
                                        color: product.in_stock
                                            ? AppColors.onPrimary
                                            : AppColors.gray2,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Black brand tag with yellow text, flush to the image well's top-start.
class _BrandTag extends StatelessWidget {
  const _BrandTag({required this.name});
  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.chrome,
        borderRadius: BorderRadiusDirectional.only(
          bottomEnd: Radius.circular(12),
        ),
      ),
      child: Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// Small gray spec chip (size / year).
class _SpecChip extends StatelessWidget {
  const _SpecChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 20,
      margin: const EdgeInsetsDirectional.only(end: 6),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.gray4,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textDirection: TextDirection.ltr,
        style: const TextStyle(
          color: AppColors.gray2,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Soft-yellow "Free installation" tag shown on tire cards.
class _FreeInstallTag extends StatelessWidget {
  const _FreeInstallTag({required this.label, this.promo = false});
  final String label;
  final bool promo;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 20,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: promo ? AppColors.primary : AppColors.primarySubtle,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!promo) ...[
            const Icon(
              Icons.build_outlined,
              size: 11,
              color: Color(0xFF8A6100),
            ),
            const SizedBox(width: 3),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: promo ? AppColors.onPrimary : const Color(0xFF8A6100),
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 32px white circular favorite toggle inside a 44px tap target.
class _FavoriteButton extends StatelessWidget {
  const _FavoriteButton({
    required this.isFavorited,
    required this.label,
    required this.onTap,
  });

  final bool isFavorited;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkResponse(
        radius: 22,
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.card,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.gray),
              ),
              child: Icon(
                isFavorited
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                size: 18,
                color: isFavorited
                    ? AppColors.error
                    : AppColors.foregroundLight,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 32px circular compare toggle (44px tap target), under the favorite button.
class _CompareButton extends StatelessWidget {
  const _CompareButton({
    required this.active,
    required this.label,
    required this.onTap,
  });
  final bool active;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkResponse(
        radius: 22,
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: active ? AppColors.primary : AppColors.card,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.compare_arrows_rounded,
                size: 18,
                color: AppColors.foregroundLight,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Image aspect ratio (width / height) of the card's image area.
const double kProductImageAspect = 1.0;

/// Compact star row (full / half / empty) that never clips fractional values.
class StarRating extends StatelessWidget {
  const StarRating({super.key, required this.rating, this.size = 14});

  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= 5; i++)
            Icon(
              rating >= i - 0.25
                  ? Icons.star_rounded
                  : (rating >= i - 0.75
                        ? Icons.star_half_rounded
                        : Icons.star_outline_rounded),
              size: size,
              color: const Color(0xFFFFB400),
            ),
        ],
      ),
    );
  }
}

class _DiscountPill extends StatelessWidget {
  const _DiscountPill({required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.error,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Text(
          '-$percent%',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

/// Product badge pill (special_offer / best_seller / best_choice / new).
class ProductBadge extends StatelessWidget {
  const ProductBadge({super.key, required this.content, this.large = false});

  final String content;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final (Color bg, IconData icon, Color iconColor) = switch (content) {
      'special_offer' => (
        const Color(0xFFAE1819),
        Icons.percent,
        const Color(0xFFFFD166),
      ),
      'best_seller' => (
        AppColors.primary,
        Icons.workspace_premium,
        const Color(0xFF5C4033),
      ),
      'best_choice' => (
        const Color(0xFF2E7D32),
        Icons.price_check,
        const Color(0xFF00F40A),
      ),
      'new' => (
        const Color(0xFF1976D2),
        Icons.fiber_new,
        const Color(0xFFB4DDFF),
      ),
      _ => (AppColors.primary, Icons.workspace_premium, Colors.white),
    };
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: large ? 12 : 6,
        vertical: large ? 4 : 2,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: large ? 14 : 12, color: iconColor),
          const SizedBox(width: 2),
          Flexible(
            child: Text(
              switch (content) {
                'special_offer' => context.l10n.specialOffer,
                'best_seller' => context.l10n.bestSeller,
                'best_choice' => context.l10n.bestChoice,
                'new' => context.l10n.newBadge,
                _ => content.split('_').join(' '),
              },
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white,
                fontSize: large ? 12 : 11,
                fontWeight: FontWeight.w800,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
