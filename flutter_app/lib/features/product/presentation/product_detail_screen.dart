import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/format.dart';
import '../../../core/utils/protected_action.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../../cart/providers/cart_provider.dart';
import '../../favorites/providers/favorites_provider.dart';
import '../../settings/data/public_settings_repository.dart';
import '../../compare/providers/compare_provider.dart';
import '../data/product_repository.dart';
import 'write_review_sheet.dart';
import '../models/product.dart';

/// Product detail: swipeable full-bleed gallery (Hero from the card, page
/// dots) under a collapsing app bar with back / favorite / share, a price
/// block, collapsible Specs / Description / Warranty / Reviews sections and a
/// sticky bottom bar (price + Add to cart). Review writing lives in the web's
/// order flow, so it is not offered here.
class ProductDetailScreen extends ConsumerWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final int productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productAsync = ref.watch(productDetailProvider(productId));

    return productAsync.when(
      data: (product) => _ProductDetailBody(product: product),
      loading: () => AppScaffold(
        body: ListView(
          padding: const EdgeInsets.all(AppSpacing.gutter),
          physics: const NeverScrollableScrollPhysics(),
          children: const [
            ShimmerBox(
              light: true,
              width: double.infinity,
              height: 300,
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
            SizedBox(height: AppSpacing.lg),
            ShimmerBox(
              light: true,
              width: double.infinity,
              height: 120,
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
            SizedBox(height: AppSpacing.lg),
            ShimmerBox(
              light: true,
              width: double.infinity,
              height: 64,
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
          ],
        ),
      ),
      error: (error, _) => AppScaffold(
        body: ErrorState(
          message: errorMessage(error),
          onRetry: () => ref.invalidate(productDetailProvider(productId)),
        ),
      ),
    );
  }
}

class _ProductDetailBody extends ConsumerStatefulWidget {
  const _ProductDetailBody({required this.product});

  final Product product;

  @override
  ConsumerState<_ProductDetailBody> createState() => _ProductDetailBodyState();
}

class _ProductDetailBodyState extends ConsumerState<_ProductDetailBody> {
  final _scroll = ScrollController();
  bool _adding = false;
  bool _collapsed = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  double get _expandedHeight =>
      (MediaQuery.sizeOf(context).width).clamp(260.0, 420.0);

  void _onScroll() {
    final collapsed =
        _scroll.hasClients &&
        _scroll.offset > _expandedHeight - kToolbarHeight - 24;
    if (collapsed != _collapsed) setState(() => _collapsed = collapsed);
  }

  /// Web `Actions.tsx`: both buttons open one quantity picker; [buy] skips
  /// the cart page and opens checkout.
  Future<void> _addToCart({bool buy = false}) async {
    final qty = await showQuantitySheet(
      context,
      product: widget.product,
      confirmLabel: buy ? context.l10n.buyNow : context.l10n.addToCart,
    );
    if (qty == null || !mounted) return;
    HapticFeedback.lightImpact();
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final router = GoRouter.maybeOf(context);
    setState(() => _adding = true);
    final cart = ref.read(cartProvider.notifier);
    final error = buy
        ? await cart.buyNow(widget.product.id, qty)
        : await cart.addProduct(widget.product.id, qty);
    if (!mounted) return;
    setState(() => _adding = false);
    if (buy && error == null) {
      router?.push('/checkout');
      return;
    }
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

  void _share() {
    final p = widget.product;
    Clipboard.setData(
      ClipboardData(text: '${p.name} - ${formatIqd(p.effective_price)}'),
    );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.l10n.productCopied)));
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/store');
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final l10n = context.l10n;
    final fav = ref.watch(favoritesProvider).contains(product.id);
    final images = [
      for (final i in product.images) i.url,
      if (product.images.isEmpty && product.primary_image != null)
        product.primary_image!,
    ];

    return Scaffold(
      backgroundColor: AppColors.page,
      bottomNavigationBar: StickyBottomBar(
        label: l10n.price,
        value: PriceText(
          price: product.effective_price,
          oldPrice: product.has_discount ? product.price : null,
          fontSize: 18,
        ),
        action: Row(
          children: [
            Tooltip(
              message: l10n.addToCart,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.square(AppSpacing.buttonHeight),
                  padding: EdgeInsets.zero,
                  side: const BorderSide(color: AppColors.foregroundLight),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.button),
                  ),
                ),
                onPressed: product.in_stock && !_adding ? _addToCart : null,
                child: Icon(
                  Icons.add_shopping_cart_rounded,
                  semanticLabel: l10n.addToCart,
                  color: AppColors.foregroundLight,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: PrimaryButton(
                label: l10n.buyNow,
                icon: Icons.bolt_rounded,
                loading: _adding,
                onPressed: product.in_stock && !_adding
                    ? () => _addToCart(buy: true)
                    : null,
              ),
            ),
          ],
        ),
      ),
      body: CustomScrollView(
        controller: _scroll,
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: _expandedHeight,
            backgroundColor: AppColors.card,
            surfaceTintColor: Colors.transparent,
            scrolledUnderElevation: 1,
            automaticallyImplyLeading: false,
            leadingWidth: 56,
            leading: _RoundAction(
              icon: Icons.arrow_back,
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: _back,
            ),
            title: AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: _collapsed ? 1 : 0,
              child: Text(
                product.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.section,
              ),
            ),
            actions: [
              _RoundAction(
                icon: fav ? Icons.favorite : Icons.favorite_border,
                color: fav ? AppColors.error : null,
                tooltip: fav
                    ? l10n.removeFromFavoritesLabel
                    : l10n.addToFavoritesLabel,
                onPressed: () => requireAuth(
                  context,
                  ref,
                  () => ref.read(favoritesProvider.notifier).toggle(product.id),
                ),
              ),
              _RoundAction(
                icon: Icons.compare_arrows_rounded,
                color: ref.watch(compareProvider).contains(product.id)
                    ? AppColors.primary
                    : null,
                tooltip: l10n.compareAdd,
                onPressed: () {
                  if (!ref.read(compareProvider.notifier).toggle(product.id)) {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(SnackBar(content: Text(l10n.compareFull)));
                  }
                },
              ),
              _RoundAction(
                icon: Icons.ios_share,
                tooltip: l10n.shareProduct,
                onPressed: _share,
              ),
              const SizedBox(width: AppSpacing.xs),
            ],
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.pin,
              background: _Gallery(
                productId: product.id,
                images: images,
                badge: product.badges.isEmpty ? null : product.badges.first,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(AppSpacing.gutter),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _PriceBlock(product: product),
                // Gift / offer banners: brand banner (admin → Brands) then
                // the global ones (admin → Settings), as on the web card.
                for (final src in [
                  ?product.brand.card_banner,
                  ..._cardBanners(ref),
                ])
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadii.md),
                      child: CachedNetworkImage(
                        imageUrl: src,
                        fit: BoxFit.fitWidth,
                        errorWidget: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.md),
                _Section(
                  title: l10n.sectionSpecs,
                  initiallyExpanded: true,
                  child: _SpecGrid(product: product),
                ),
                const SizedBox(height: AppSpacing.md),
                _Section(
                  title: l10n.sectionDescription,
                  initiallyExpanded: true,
                  child: _Description(
                    text: product.description ?? product.short_description,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _Section(
                  title: l10n.sectionWarranty,
                  child: _Warranty(product: product),
                ),
                const SizedBox(height: AppSpacing.md),
                _ReviewsSection(productId: product.id),
                const SizedBox(height: AppSpacing.lg),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.color,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String tooltip;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: AppSpacing.sm),
        child: Material(
          color: AppColors.card,
          shape: const CircleBorder(side: BorderSide(color: AppColors.gray)),
          elevation: 0,
          shadowColor: Colors.black12,
          child: InkResponse(
            onTap: onPressed,
            radius: 22,
            child: SizedBox(
              width: AppSpacing.minTap,
              height: AppSpacing.minTap,
              child: Tooltip(
                message: tooltip,
                child: Icon(
                  icon,
                  size: 20,
                  color: color ?? AppColors.foregroundLight,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Gallery extends StatefulWidget {
  const _Gallery({
    required this.productId,
    required this.images,
    required this.badge,
  });

  final int productId;
  final List<String> images;
  final String? badge;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final images = widget.images.isEmpty ? <String?>[null] : widget.images;
    return ColoredBox(
      color: AppColors.card,
      child: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            itemCount: images.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (_, i) {
              Widget img = SizedBox.expand(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    MediaQuery.paddingOf(context).top + 56,
                    AppSpacing.xl,
                    AppSpacing.xl,
                  ),
                  child: AppNetworkImage(url: images[i], fit: BoxFit.contain),
                ),
              );
              if (i == 0)
                img = Hero(tag: productHeroTag(widget.productId), child: img);
              return img;
            },
          ),
          if (widget.badge != null)
            PositionedDirectional(
              start: AppSpacing.lg,
              bottom: AppSpacing.lg,
              child: ProductBadge(content: widget.badge!, large: true),
            ),
          if (images.length > 1)
            Positioned(
              left: 0,
              right: 0,
              bottom: AppSpacing.md,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < images.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: i == _page ? 20 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: i == _page ? AppColors.primary : AppColors.gray,
                        borderRadius: BorderRadius.circular(3),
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

List<String> _cardBanners(WidgetRef ref) {
  final img = ref.watch(publicSettingsProvider).value?.images;
  return [?img?['card_banner_1'], ?img?['card_banner_2']];
}

class _PriceBlock extends StatelessWidget {
  const _PriceBlock({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final discount = product.has_discount && product.price > 0
        ? ((product.price - product.effective_price) / product.price * 100)
              .round()
        : 0;
    final isTire = product.tire_spec != null || product.type == 'tire';
    final warranty = product.manufacturer_warranty_months;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            StatusPill(
              label: product.brand.name,
              color: AppColors.primary,
              background: AppColors.chrome,
            ),
            StatusPill(
              label: product.in_stock ? l10n.availableNow : l10n.notAvailable,
              color: product.in_stock ? AppColors.green : AppColors.error,
              background: product.in_stock
                  ? AppColors.successSubtle
                  : AppColors.errorSubtle,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          product.name,
          style: AppTextStyles.title.copyWith(fontWeight: FontWeight.w800),
        ),
        if ((product.expert_rating ?? 0) > 0) ...[
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              const Icon(
                Icons.star_rounded,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  '${l10n.expertOpinion}: ${product.expert_rating!.toStringAsFixed(1)}',
                  style: AppTextStyles.bodyStrong,
                ),
              ),
            ],
          ),
        ],
        if ((product.usage_notes ?? '').isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(product.usage_notes!, style: AppTextStyles.body),
        ],
        if (product.sales_count > 0 ||
            product.views_count > 0 ||
            product.installation_minutes != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            [
              if (product.sales_count > 0)
                l10n.soldCount(formatNumber(product.sales_count)),
              if (product.views_count > 0)
                l10n.viewsCount(formatNumber(product.views_count)),
              if (product.installation_minutes != null)
                l10n.fittingTime(product.installation_minutes!),
            ].join('  ·  '),
            style: AppTextStyles.caption,
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              formatIqd(product.effective_price),
              style: AppTextStyles.display,
            ),
            if (product.has_discount)
              Text(
                formatIqd(product.price),
                style: AppTextStyles.body.copyWith(
                  color: AppColors.gray5,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            if (discount > 0)
              StatusPill(
                label: '-$discount%',
                color: AppColors.foregroundDark,
                background: AppColors.error,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            if (isTire) ...[
              Expanded(
                child: _FeatureTile(
                  icon: Icons.build_outlined,
                  label: l10n.freeInstallation,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
            if (warranty > 0) ...[
              Expanded(
                child: _FeatureTile(
                  icon: Icons.verified_user_outlined,
                  label: l10n.productWarrantyMonths(warranty),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
            Expanded(
              child: _FeatureTile(
                icon: Icons.local_shipping_outlined,
                label: l10n.productFastDelivery,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        _InfoRow(
          icon: Icons.check_circle_outline,
          text: l10n.priceIncludesInstallationAndBalancing,
        ),
        const SizedBox(height: AppSpacing.sm),
        _InfoRow(
          icon: Icons.local_shipping_outlined,
          text: l10n.shippingAvailableAllGovernorates,
        ),
      ],
    );
  }
}

/// Icon + label tile (free installation / warranty / delivery).
class _FeatureTile extends StatelessWidget {
  const _FeatureTile({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadii.xxl),
        border: Border.all(color: AppColors.gray),
      ),
      child: Column(
        children: [
          Icon(icon, size: 24, color: AppColors.foregroundLight),
          const SizedBox(height: AppSpacing.sm),
          Text(
            label,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.label.copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.primary),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.foregroundLight,
            ),
          ),
        ),
      ],
    );
  }
}

/// Card with a collapsible body (title row toggles).
class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.child,
    this.initiallyExpanded = false,
    this.trailing,
  });

  final String title;
  final Widget child;
  final bool initiallyExpanded;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          tilePadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          childrenPadding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
          shape: const Border(),
          collapsedShape: const Border(),
          iconColor: AppColors.foregroundLight,
          collapsedIconColor: AppColors.gray2,
          title: Text(title, style: AppTextStyles.section),
          trailing: trailing,
          children: [child],
        ),
      ),
    );
  }
}

class _Description extends StatelessWidget {
  const _Description({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTextStyles.body.copyWith(color: AppColors.gray2),
    );
  }
}

class _SpecGrid extends StatelessWidget {
  const _SpecGrid({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tire = product.tire_spec;
    final battery = product.battery_spec;
    final isBattery = product.type == 'battery';
    final specs = isBattery
        ? <(String, String, bool)>[
            (l10n.cca, (battery?.cca ?? 0) > 0 ? '${battery!.cca}' : '', false),
            (l10n.countryOfOrigin, product.brand.country, false),
            (l10n.make, product.brand.name, false),
            (l10n.sizeCode, battery?.size_code ?? '', false),
            (
              l10n.manufactureYear,
              product.manufacture_year > 0 ? '${product.manufacture_year}' : '',
              false,
            ),
            (l10n.batteryType, battery?.battery_type ?? '', false),
            (
              l10n.voltageAndCapacity,
              (battery?.voltage ?? 0) > 0
                  ? '${battery!.voltage} V (${battery.ampere_hour} A/H)'
                  : '',
              true,
            ),
          ]
        : <(String, String, bool)>[
            (l10n.size, tire?.size_string ?? '', true),
            (l10n.countryOfOrigin, product.brand.country, false),
            (l10n.make, product.brand.name, false),
            (l10n.treadPattern, product.pattern_name ?? '', false),
            (
              l10n.manufactureYear,
              product.manufacture_year > 0 ? '${product.manufacture_year}' : '',
              false,
            ),
            (l10n.usageType, tire?.usage_type ?? '', false),
            (
              l10n.loadAndSpeed,
              '${tire?.load_index ?? ''}${tire?.speed_rating ?? ''}',
              true,
            ),
            if (tire?.noise_db != null)
              (l10n.noiseLevel, '${tire!.noise_db} dB', true),
            if (tire?.weight_kg != null)
              (l10n.tireWeight, '${tire!.weight_kg} kg', true),
          ];

    return LayoutBuilder(
      builder: (context, c) {
        final w = (c.maxWidth - AppSpacing.sm) / 2;
        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final (title, body, ltr) in specs)
              if (body.isNotEmpty)
                SizedBox(
                  width: w,
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.gray4,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: AppTextStyles.caption),
                        const SizedBox(height: AppSpacing.xs),
                        Directionality(
                          textDirection: ltr
                              ? TextDirection.ltr
                              : Directionality.of(context),
                          child: Text(body, style: AppTextStyles.bodyStrong),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }
}

class _Warranty extends StatelessWidget {
  const _Warranty({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget item(
      IconData icon,
      String title,
      String body, {
      bool highlight = false,
    }) => Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlight ? AppColors.primary : AppColors.gray,
          width: 1.5,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 22,
            color: highlight ? AppColors.onPrimary : AppColors.gray2,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.foregroundLight,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  body,
                  style: const TextStyle(fontSize: 12, color: AppColors.gray2),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.dualWarrantySystem,
          style: const TextStyle(fontSize: 12, color: AppColors.gray2),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (product.manufacturer_warranty_months > 0) ...[
          item(
            Icons.shield_outlined,
            l10n.manufacturesWarranty,
            '${l10n.manufacturesWarrantyDescription} ${product.manufacturer_warranty_months} ${l10n.months}',
            highlight: true,
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        item(
          Icons.storefront_outlined,
          l10n.authorizedWarranty,
          l10n.tireMaxExclusiveMaintenance,
        ),
      ],
    );
  }
}

class _ReviewsSection extends ConsumerWidget {
  const _ReviewsSection({required this.productId});

  final int productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final reviewsAsync = ref.watch(productReviewsProvider(productId));
    return reviewsAsync.when(
      loading: () => const ShimmerBox(
        light: true,
        width: double.infinity,
        height: 64,
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      error: (error, _) => _Section(
        title: l10n.userReviews,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: () => ref.invalidate(productReviewsProvider(productId)),
            child: Text(l10n.retry),
          ),
        ),
      ),
      data: (state) => _Section(
        title: l10n.userReviews,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star, size: 18, color: Color(0xFFFFC107)),
            const SizedBox(width: AppSpacing.xs),
            Text(
              '${state.ratingCount}',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.foregroundLight,
              ),
            ),
            const Icon(Icons.expand_more, color: AppColors.gray2),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.rate_review_outlined, size: 18),
                label: Text(l10n.writeAReview),
                onPressed: () => requireAuth(
                  context,
                  ref,
                  () => showWriteReviewSheet(context, productId),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            state.reviews.isEmpty
                ? Text(
                    l10n.noReviews,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.gray2,
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final review in state.reviews)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: Container(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              color: AppColors.gray4,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        review.customer.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.foregroundLight,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      formatDateLocalized(
                                        'd/M/y',
                                        review.created_at.toLocal(),
                                      ),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.gray2,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  review.comment,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: AppColors.foregroundLight,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
          ],
        ),
      ),
    );
  }
}

/// Quantity picker shared by "Add to cart" and "Buy now" (web `Actions.tsx`
/// dialog). Returns the chosen quantity, or null when dismissed.
Future<int?> showQuantitySheet(
  BuildContext context, {
  required Product product,
  required String confirmLabel,
}) {
  final max = product.stock < 1 ? 1 : product.stock;
  // tires are sold as a set of 4, like the web
  var qty = product.type == 'tire' ? (max < 4 ? max : 4) : 1;
  return showAppBottomSheet<int>(
    context,
    (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        final l = ctx.l10n;
        Widget step(IconData icon, String label, int? next) =>
            IconButton.filledTonal(
              tooltip: label,
              onPressed: next == null ? null : () => setState(() => qty = next),
              icon: Icon(icon),
            );
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.gutter),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.selectQuantity, style: AppTextStyles.title),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.primary),
                        borderRadius: BorderRadius.circular(AppRadii.full),
                      ),
                      padding: const EdgeInsets.all(4),
                      child: Row(
                        children: [
                          step(
                            Icons.remove_rounded,
                            '-',
                            qty > 1 ? qty - 1 : null,
                          ),
                          SizedBox(
                            width: 44,
                            child: Text(
                              '$qty',
                              textAlign: TextAlign.center,
                              style: AppTextStyles.title,
                            ),
                          ),
                          step(
                            Icons.add_rounded,
                            '+',
                            qty < max ? qty + 1 : null,
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Text(
                      formatIqd(product.effective_price * qty),
                      style: AppTextStyles.title,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                PrimaryButton(
                  label: confirmLabel,
                  onPressed: () => Navigator.of(ctx).pop(qty),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
