import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/device_state.dart';
import '../../core/theme/app_colors.dart';
import '../../features/cart/presentation/cart_sheet.dart';
import '../../features/cart/providers/cart_provider.dart';
import '../../features/compare/providers/compare_provider.dart';
import '../../features/favorites/providers/favorites_provider.dart';
import '../../features/product/models/product.dart';
import '../../l10n/l10n.dart';
import '../sheets/product_alert_sheet.dart';
import '../sheets/whatsapp_help_sheet.dart';
import 'app_feedback.dart';
import 'shimmer_box.dart';
import 'tm_icon.dart';
import 'tm_widgets.dart';

/// Default Hero tag for a product's main image (card -> detail gallery).
Object productHeroTag(int id) => 'product-image-$id';

/// Spec line under the name (web card): `205/55 R16   91V` for tyres,
/// `12V · 60Ah   540A` for batteries. Always LTR.
String productSpecLine(Product p) {
  final b = p.battery_spec;
  if (p.type == 'battery' && b != null) {
    return '${b.voltage}V · ${b.ampere_hour}Ah   ${b.cca}A';
  }
  final t = p.tire_spec;
  return '${productSize(p)}   ${t == null ? '' : '${t.load_index}${t.speed_rating}'}'
      .trim();
}

/// Catalogue card of the redesign (web `ProductCard.tsx`, phone layout): a
/// full-width white panel with the stock tag, favourite heart and "+ قارن"
/// (tyres) on top; image beside name and LTR size; price, old price and
/// "للقطعة"; then "اختار الكمية" + "أضف للسلة". Products that cannot be bought
/// show "السعر عند التوفر" / "التفاصيل" + "بلغني لما يتوفر" instead; in stock
/// without a price: "السعر غير معروض حاليا" + "اسأل عن السعر" (WhatsApp).
///
/// Sizes itself to its content: use it in a list ([ProductGrid] /
/// [SliverProductGrid]), not in a fixed-height grid cell.
/// Pass [heroTag] when the product may appear twice on one screen.
class ProductCard extends ConsumerWidget {
  const ProductCard({super.key, required this.product, this.heroTag});

  final Product product;
  final Object? heroTag;

  Future<void> _addToCart(BuildContext context, WidgetRef ref) async {
    HapticFeedback.lightImpact();
    final messenger = ScaffoldMessenger.of(context);
    final error = await ref
        .read(cartProvider.notifier)
        .addProduct(product.id, 1);
    if (error != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
      // as web `open('cart')`
    } else if (context.mounted) {
      showCartSheet(context);
    }
  }

  void _toggleCompare(BuildContext context, WidgetRef ref) {
    final had = ref.read(compareProvider).contains(product.id);
    if (!ref.read(compareProvider.notifier).toggle(product.id)) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(context.l10n.compareFull)));
      // the second tyre opens the comparison, as on the web
    } else if (!had && ref.read(compareProvider).length >= 2) {
      GoRouter.maybeOf(context)?.push('/compare');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final p = product;
    final buyable = canBuy(p);
    final stocked = p.in_stock && p.stock > 0;
    final ask = stocked && !buyable; // in stock without a price
    final liked = ref.watch(favoritesProvider).contains(p.id);
    final inCompare = ref.watch(compareProvider).contains(p.id);
    final spec = productSpecLine(p);
    void open() => context.push('/product/${p.id}');

    return TmPanel(
      padding: const EdgeInsets.fromLTRB(14, 11, 14, 15),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: TmStockTag(inStock: stocked),
                ),
              ),
              Semantics(
                button: true,
                toggled: liked,
                label: liked
                    ? l.removeFromFavoritesLabel
                    : l.addToFavoritesLabel,
                child: InkResponse(
                  radius: 22,
                  // guests keep favourites on the device (web `useFav`)
                  onTap: () {
                    ref
                        .read(favoritesProvider.notifier)
                        .toggle(p.id)
                        .catchError((Object _) {});
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(liked ? l.tmFavRemoved : l.tmFavAdded),
                        ),
                      );
                  },
                  child: SizedBox(
                    width: 44,
                    height: 42,
                    child: Center(
                      child: TmIcon(
                        TmIcons.heart,
                        filled: liked,
                        color: liked ? AppColors.heart : AppColors.ink,
                      ),
                    ),
                  ),
                ),
              ),
              if (p.type == 'tire')
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: InkWell(
                      onTap: () => _toggleCompare(context, ref),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 42),
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          inCompare ? l.tmCmpAdded : l.tmCmpAdd,
                          style: const TextStyle(
                            color: Color(0xFF494949),
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          InkWell(
            onTap: open,
            child: Row(
              children: [
                SizedBox(
                  width: 106,
                  height: 107,
                  child: Hero(
                    tag: heroTag ?? productHeroTag(p.id),
                    child: AppNetworkImage(
                      url: productImage(p),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          height: 1.4,
                        ),
                      ),
                      if (spec.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        LtrText(
                          spec,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          if (p.effective_price > 0)
            Row(
              children: [
                Expanded(
                  child: PriceText(
                    price: p.effective_price,
                    oldPrice: p.has_discount ? p.price : null,
                    fontSize: 20,
                    inline: true,
                  ),
                ),
                Text(
                  l.tmCardPerUnit,
                  style: const TextStyle(fontSize: 14, color: AppColors.muted),
                ),
              ],
            )
          else
            Text(
              ask ? l.tmCardAskNote : l.tmCardPriceLater,
              style: const TextStyle(fontSize: 14, color: AppColors.muted),
            ),
          const SizedBox(height: 13),
          Row(
            children: [
              Expanded(
                child: buyable
                    ? TmButton(
                        label: l.tmCardChooseQty,
                        fontSize: 14,
                        onPressed: open,
                      )
                    : TmButton(
                        label: l.tmCardDetails,
                        fontSize: 14,
                        style: TmButtonStyle.outline,
                        onPressed: open,
                      ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: buyable
                    ? TmButton(
                        label: l.tmCardAddToCart,
                        fontSize: 14,
                        style: TmButtonStyle.outline,
                        onPressed: () => _addToCart(context, ref),
                      )
                    : ask
                    ? TmButton(
                        label: l.tmCardAskPrice,
                        fontSize: 14,
                        onPressed: () => showWhatsAppHelp(
                          context,
                          lead: l.tmCardAskLead(p.name, productSize(p)),
                        ),
                      )
                    : TmAlertButton(product: p),
              ),
            ],
          ),
        ],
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
