import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/device_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/format.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../../cart/presentation/cart_sheet.dart';
import '../../cart/providers/cart_provider.dart';
import '../../compare/providers/compare_provider.dart';
import '../../favorites/providers/favorites_provider.dart';
import '../../settings/data/public_settings_repository.dart';
import '../data/product_repository.dart';
import '../models/product.dart';
import 'product_logic.dart';
import 'product_reviews.dart';

const _h2 = TextStyle(fontSize: 22, fontWeight: FontWeight.w700, height: 1.4);
const _body = TextStyle(fontSize: 15, height: 1.9);
const _gap = SizedBox(height: 16);

/// Product page of the redesign (web `ProductView.tsx`, phone layout).
class ProductDetailScreen extends ConsumerWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final int productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(productDetailProvider(productId))
        .when(
          data: (product) => _ProductBody(product: product),
          loading: () => const AppScaffold(body: SkeletonList()),
          error: (error, _) => AppScaffold(
            body: ErrorState(
              message: errorMessage(error),
              onRetry: () => ref.invalidate(productDetailProvider(productId)),
            ),
          ),
        );
  }
}

class _ProductBody extends ConsumerStatefulWidget {
  const _ProductBody({required this.product});
  final Product product;

  @override
  ConsumerState<_ProductBody> createState() => _ProductBodyState();
}

class _ProductBodyState extends ConsumerState<_ProductBody> {
  late final WaLeadNotifier _lead = ref.read(waLeadProvider.notifier);
  final _qtyKey = GlobalKey();
  final _descKey = GlobalKey();
  final _specsKey = GlobalKey();
  final _videoKey = GlobalKey();
  final _reviewsKey = GlobalKey();

  int _q = 1;
  int _frame = 0;
  bool _gauge = false;
  bool _busy = false;
  Timer? _slides;

  Product get p => widget.product;
  bool get _battery => p.battery_spec != null;
  String get _size => pageSize(p);

  // in stock without a price: the expert gives it (web `ask`)
  bool get _ask => p.in_stock && p.stock > 0 && !canBuy(p);

  String get _leadText {
    final l = context.l10n;
    return l.tmProductWaLead(p.name, _size).trim() +
        (canBuy(p)
            ? l.tmProductWaQty(_q)
            : (_ask ? l.tmProductWaPrice : l.tmProductWaWhen));
  }

  void _help() => showWhatsAppHelp(
    context,
    lead: _leadText,
    body: _battery ? context.l10n.tmProductHelpBattery : null,
  );

  // providers cannot change while the tree builds
  void _syncLead() {
    final text = _leadText;
    final body = _battery ? context.l10n.tmProductHelpBattery : null;
    Future.microtask(() => _lead.put(this, text, body));
  }

  @override
  void initState() {
    super.initState();
    final seen = SeenProduct.of(p);
    final recent = ref.read(recentlyViewedProvider.notifier);
    Future.microtask(() => recent.add(seen));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncLead();
    });
  }

  @override
  void dispose() {
    _slides?.cancel();
    final lead = _lead;
    Future.microtask(() => lead.clear(this));
    super.dispose();
  }

  void _jump(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 300),
    );
  }

  void _snack(String text, {bool cart = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          persist: false,
          content: Text(text),
          action: cart
              ? SnackBarAction(
                  label: context.l10n.viewCart,
                  onPressed: () => showCartSheet(context),
                )
              : null,
        ),
      );
  }

  Future<void> _buy(bool direct, AddonProduct? gauge) async {
    final l = context.l10n;
    final cart = ref.read(cartProvider.notifier);
    final inCart =
        ref
            .read(cartProvider)
            .value
            ?.items
            .where((i) => i.product_id == p.id)
            .firstOrNull
            ?.quantity ??
        0;
    if (inCart + _q > p.stock) return _snack(l.tmProductOverStock, cart: true);
    setState(() => _busy = true);
    // awaited one after the other so the two cart writes never race
    var error = gauge == null ? null : await cart.addProduct(gauge.id, 1);
    error ??= direct
        ? await cart.buyNow(p.id, inCart + _q)
        : await cart.addProduct(p.id, _q);
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) return _snack(error);
    if (direct) {
      GoRouter.maybeOf(context)?.push('/checkout');
    } else {
      showCartSheet(context); // as web `open('cart')`
    }
  }

  void _toggleCompare() {
    if (!ref.read(compareProvider.notifier).toggle(p.id)) {
      _snack(context.l10n.compareFull);
    }
  }

  void _compareWith(Product other) {
    final compare = ref.read(compareProvider.notifier);
    for (final id in [p.id, other.id]) {
      if (!ref.read(compareProvider).contains(id)) compare.toggle(id);
    }
    GoRouter.maybeOf(context)?.push('/compare');
  }

  void _toggleSlides(int count) => setState(() {
    if (_slides != null) {
      _slides!.cancel();
      _slides = null;
    } else {
      _slides = Timer.periodic(
        const Duration(milliseconds: 2200),
        (_) => setState(() => _frame = (_frame + 1) % count),
      );
    }
  });

  Widget _wa(String label, {double? radius, double fontSize = 15}) => TmButton(
    label: label,
    style: TmButtonStyle.whatsapp,
    expand: radius != null,
    radius: radius,
    height: radius != null ? 44 : AppSpacing.buttonHeight,
    fontSize: fontSize,
    onPressed: _help,
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final settings = ref.watch(publicSettingsProvider).value;
    final cartItems = ref.watch(cartProvider).value?.items ?? const [];
    final video = ref.watch(productVideoProvider(p.id)).value;
    final related = ref.watch(relatedProductsProvider(p.id)).value ?? const [];
    final liked = ref.watch(favoritesProvider).contains(p.id);
    final inCompare = ref.watch(compareProvider).contains(p.id);

    final tire = p.type == 'tire';
    final bat = p.battery_spec;
    final ts = p.tire_spec;
    final buyable = canBuy(p);
    final available = p.in_stock && p.stock > 0;
    final rating = productRating(p);
    final warranty = warrantyMonths(p);
    final photos = p.images.isNotEmpty
        ? [for (final i in p.images) i.url]
        : [productImage(p) ?? ''];
    final frame = _frame % photos.length;

    final addon = addonFor(p, settings?.addonProduct);
    final gaugeInCart =
        addon != null && cartItems.any((i) => i.product_id == addon.id);
    final gaugeOn = addon != null && _gauge && !gaugeInCart ? addon : null;
    final total = selectionTotal(p, _q, addon: gaugeOn);

    final sameSize = tire && _size.isNotEmpty
        ? related
              .where(
                (o) =>
                    o.id != p.id && o.type == 'tire' && productSize(o) == _size,
              )
              .toList()
        : const <Product>[];
    final other = sameSize.firstOrNull;
    // sold out: up to three tyres of the same size that can be bought now
    // (the API sends them first, cheapest first)
    final alts = available
        ? const <Product>[]
        : sameSize.where(canBuy).take(3).toList();
    final text = (p.description ?? '').isNotEmpty
        ? p.description!
        : p.short_description;
    final blocks = describe(text);
    final stats = <(String, String)>[
      if (ts != null) ...[
        ('${ts.width} mm', l.tmProductStatWidth),
        ('${ts.aspect_ratio}%', l.tmProductStatAspect),
        ('R${ts.rim_diameter}', l.tmProductStatRim),
        (rating, l.tmProductStatLoad),
      ] else if (bat != null) ...[
        ('${bat.voltage} V', l.tmProductStatVoltage),
        ('${bat.ampere_hour} Ah', l.tmProductStatCapacity),
        ('${bat.cca} A', l.tmProductStatCca),
        (bat.size_code, l.tmProductStatCode),
      ],
    ];
    final branchPic = settings
        ?.images[_battery ? 'service_image_battery' : 'service_image_tire'];
    void services() => GoRouter.maybeOf(context)?.push('/services');

    return Scaffold(
      backgroundColor: AppColors.page,
      appBar: TmAppBar(title: context.l10n.tmProductTitle),
      bottomNavigationBar: _PinBar(
        product: p,
        size: _size,
        onProduct: () => _jump(_qtyKey),
        price: buyable
            ? (
                l.tmProductPinQty(_q) +
                    (gaugeOn != null ? l.tmProductPinGauge : '') +
                    l.tmProductPinEdit,
                formatIqd(total),
              )
            : null,
        action: buyable
            ? TmButton(
                label: l.tmProductBuyNow,
                height: 44,
                fontSize: 14,
                onPressed: _busy ? null : () => _buy(true, gaugeOn),
              )
            : _ask
            ? TmButton(
                label: l.tmProductAskPrice,
                height: 44,
                fontSize: 13,
                onPressed: _help,
              )
            // yellow on the web (`.pinbar .ghost`)
            : TmAlertButton(
                product: p,
                style: TmButtonStyle.primary,
                height: 44,
                fontSize: 13,
              ),
        wa: _wa(l.tmProductWaExpert, radius: 10, fontSize: 13),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.gutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── gallery + decision ──
            TmPanel(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          button: true,
                          label: l.tmProductZoom,
                          child: InkWell(
                            onTap: () => showTmSheet<void>(
                              context,
                              title: p.name,
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: AppNetworkImage(
                                  url: photos[frame],
                                  fit: BoxFit.contain,
                                  height:
                                      MediaQuery.sizeOf(context).height * .6,
                                ),
                              ),
                            ),
                            child: Hero(
                              tag: productHeroTag(p.id),
                              child: AppNetworkImage(
                                url: photos[frame],
                                height: 190,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (photos.length > 1 || video != null) ...[
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 125,
                          child: Column(
                            children: [
                              Wrap(
                                alignment: WrapAlignment.center,
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  for (var j = 0; j < photos.length; j++) ...[
                                    _Thumb(
                                      url: photos[j],
                                      label: l.tmProductPhoto(j + 1),
                                      selected: j == frame,
                                      onTap: () => setState(() {
                                        _slides?.cancel();
                                        _slides = null;
                                        _frame = j;
                                      }),
                                    ),
                                    // the film sits right after the first photo,
                                    // so the customer sees there is one
                                    // shortcut: no video player package, the film opens in the system player like [VideoTile]; play it inside the gallery once a player is added
                                    if (j == 0 && video != null)
                                      _Thumb(
                                        url: video.poster ?? photos[0],
                                        label: l.tmProductFilm,
                                        film: true,
                                        onTap: () => launchUrl(
                                          Uri.parse(video.url),
                                          mode: LaunchMode.externalApplication,
                                        ),
                                      ),
                                  ],
                                ],
                              ),
                              if (photos.length > 1)
                                TextButton(
                                  onPressed: () => _toggleSlides(photos.length),
                                  child: Text(
                                    _slides != null
                                        ? l.tmProductStop
                                        : l.tmProductPlay,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: TmStockTag(inStock: available),
                        ),
                      ),
                      Semantics(
                        button: true,
                        toggled: liked,
                        label: l.tmProductFavorite,
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          // guests keep favourites on the device (web `useFav`)
                          onTap: () => ref
                              .read(favoritesProvider.notifier)
                              .toggle(p.id)
                              .catchError((Object _) {}),
                          child: SizedBox(
                            width: 44,
                            height: 44,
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
                      if (tire)
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: TextButton(
                              onPressed: _toggleCompare,
                              child: Text(
                                inCompare
                                    ? l.tmProductInCompare
                                    : l.tmProductAddCompare,
                                style: const TextStyle(
                                  color: Color(0xFF494949),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        )
                      else
                        const SizedBox(width: 44),
                    ],
                  ),
                  Text(
                    p.name,
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w700,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Wrap(
                    spacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      LtrText(
                        '$_size   $rating'.trim(),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          letterSpacing: .3,
                        ),
                      ),
                      if (warranty > 0)
                        Text(
                          l.tmProductWarranty(warranty),
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.muted,
                          ),
                        ),
                    ],
                  ),
                  if (p.effective_price > 0)
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      padding: const EdgeInsets.only(bottom: 6),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: AppColors.border),
                        ),
                      ),
                      child: Wrap(
                        spacing: 10,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            formatIqd(p.effective_price),
                            style: const TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (p.has_discount)
                            Text(
                              formatIqd(p.price),
                              style: const TextStyle(
                                fontSize: 15,
                                color: Color(0xFF707070),
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          Text(
                            l.tmProductPerPiece,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Text(
                      _ask ? l.tmProductAskNote : l.tmProductPriceLater,
                      style: const TextStyle(color: AppColors.muted),
                    ),
                  if (buyable) ...[
                    Padding(
                      key: _qtyKey,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              l.tmProductQty,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          for (final n in qtyOptions(p.stock))
                            Padding(
                              padding: const EdgeInsetsDirectional.only(
                                start: 8,
                              ),
                              child: Semantics(
                                selected: n == _q,
                                child: SizedBox(
                                  width: 48,
                                  child: TmButton(
                                    label: '$n',
                                    height: 42,
                                    style: n == _q
                                        ? TmButtonStyle.dark
                                        : TmButtonStyle.outline,
                                    onPressed: () {
                                      setState(() => _q = n);
                                      _syncLead();
                                    },
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (tire)
                      Text(switch (fitLine(_q, p.stock)) {
                        FitLine.included => l.tmProductFitIncluded,
                        FitLine.free => l.tmProductFitFree,
                        FitLine.left => l.tmProductFitLeft(p.stock),
                      }, style: const TextStyle(color: AppColors.muted)),
                    if (addon != null)
                      _Bump(
                        addon: addon,
                        inCart: gaugeInCart,
                        checked: _gauge || gaugeInCart,
                        onChanged: gaugeInCart
                            ? null
                            : (v) => setState(() => _gauge = v),
                      ),
                    if (p.type == 'battery')
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          l.tmProductBatteryNote,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              l.tmProductTotal,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            formatIqd(total),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      child: Row(
                        children: [
                          Expanded(
                            child: TmButton(
                              label: l.tmProductBuyNow,
                              onPressed: _busy
                                  ? null
                                  : () => _buy(true, gaugeOn),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TmButton(
                              label: l.tmProductAddToCart,
                              style: TmButtonStyle.outline,
                              icon: TmIcons.cart,
                              onPressed: _busy
                                  ? null
                                  : () => _buy(false, gaugeOn),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else if (_ask)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: TmButton(
                        label: l.tmProductAskPrice,
                        onPressed: _help,
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Text(l.tmProductSoldOut, style: _body),
                    ),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      if (!_ask) TmAlertButton(product: p, expand: false),
                      _wa(l.tmProductWaTalk),
                    ],
                  ),
                  if (alts.isNotEmpty) ...[
                    const Divider(height: 29, color: Color(0xFFE7E6E2)),
                    Text(
                      l.tmProductAltsTitle,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    for (final o in alts) _AltRow(product: o),
                  ],
                ],
              ),
            ),

            // ── same size ──
            if (other != null) ...[
              _gap,
              TmPanel(
                child: Column(
                  children: [
                    Text(
                      l.tmProductSame,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TmLink(
                      label: l.tmProductSameCompare,
                      trailing: const TmIcon(TmIcons.compare, size: 20),
                      onTap: () => _compareWith(other),
                    ),
                  ],
                ),
              ),
            ],

            // ── jump links ──
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Color(0xFFDDDDDD))),
              ),
              child: Row(
                children: [
                  for (final (label, key) in [
                    (l.tmProductJumpDesc, _descKey),
                    (l.tmProductJumpSpecs, _specsKey),
                    if (video != null) (l.tmProductJumpVideo, _videoKey),
                    (l.tmProductJumpReviews, _reviewsKey),
                  ])
                    Expanded(
                      child: InkWell(
                        onTap: () => _jump(key),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 49),
                          alignment: Alignment.center,
                          padding: const EdgeInsets.all(4),
                          child: Text(
                            label,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // ── description ──
            if (text.trim().isNotEmpty)
              TmPanel(
                key: _descKey,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l.tmProductAbout(p.name),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF5D5D5D),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      (p.description ?? '').isNotEmpty &&
                              p.short_description.isNotEmpty
                          ? p.short_description
                          : (p.pattern_name ?? '').isNotEmpty
                          ? p.pattern_name!
                          : p.name,
                      style: _h2,
                    ),
                    const SizedBox(height: 8),
                    for (final b in blocks)
                      if (b.kind == 'h')
                        Padding(
                          padding: const EdgeInsets.only(top: 10, bottom: 6),
                          child: Semantics(
                            header: true,
                            child: Text(
                              b.lines.first,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                height: 1.5,
                              ),
                            ),
                          ),
                        )
                      else if (b.kind == 'p')
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Text(b.lines.first, style: _body),
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Column(
                            children: [
                              for (final li in b.lines)
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('•  ', style: _body),
                                    Expanded(child: Text(li, style: _body)),
                                  ],
                                ),
                            ],
                          ),
                        ),
                    const SizedBox(height: 2),
                    Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF6F6F6),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: AppNetworkImage(
                        url: photos.length > 1 ? photos[1] : photos[0],
                        height: 180,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ],
                ),
              ),

            // ── specifications grid (the anchor stays without a spec record) ──
            SizedBox(key: _specsKey, height: 18),
            if (stats.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 13,
                  horizontal: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.ink,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    for (var r = 0; r < 2; r++)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: IntrinsicHeight(
                          child: Row(
                            children: [
                              Expanded(child: _Stat(stats[r * 2])),
                              const VerticalDivider(
                                width: 1,
                                color: Color(0xFF444444),
                              ),
                              Expanded(child: _Stat(stats[r * 2 + 1])),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),

            // ── video ──
            if (video != null) ...[
              _gap,
              TmPanel(
                key: _videoKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: VideoTile(
                        url: video.url,
                        poster: video.poster ?? productImage(p),
                        label: p.name,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Text(
                      p.name,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF5D5D5D),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _battery ? l.tmProductVideoBattery : l.tmProductVideoTire,
                      style: _h2,
                    ),
                    Text(
                      _battery
                          ? l.tmProductVideoBatteryBody
                          : l.tmProductVideoTireBody,
                      style: _body,
                    ),
                    const SizedBox(height: 10),
                    _wa(_battery ? l.tmProductWaBattery : l.tmProductWaTire),
                  ],
                ),
              ),
            ],

            // ── specs + warranty, delivery ──
            _gap,
            TmPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.tmProductSpecs, style: _h2),
                  for (final (label, value, ltr) in [
                    (
                      _battery ? l.tmProductSpecCapacity : l.tmProductSpecSize,
                      _size,
                      true,
                    ),
                    (
                      _battery ? l.tmProductSpecCca : l.tmProductSpecLoad,
                      rating,
                      true,
                    ),
                    if (warranty > 0)
                      (
                        l.tmProductSpecWarranty,
                        l.tmProductMonths(warranty),
                        false,
                      ),
                  ])
                    if (value.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: Color(0xFFEEEEEE)),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(child: Text(label)),
                            const SizedBox(width: 8),
                            ltr ? LtrText(value) : Text(value),
                          ],
                        ),
                      ),
                ],
              ),
            ),
            _gap,
            TmPanel(
              child: Row(
                children: [
                  if (branchPic != null) ...[
                    Expanded(
                      flex: 32,
                      child: AppNetworkImage(
                        url: branchPic,
                        height: 190,
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    const SizedBox(width: 15),
                  ],
                  Expanded(
                    flex: 68,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.tmProductDelivery, style: _h2),
                        Text(
                          '${l.tmProductDeliveryBody}'
                          '${tire ? ' ${l.tmProductDeliveryFit}' : ''}',
                          style: _body,
                        ),
                        TmLink(
                          label: l.tmProductBranchDetails,
                          onTap: services,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── service extras ──
            _gap,
            TmPanel(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _battery ? l.tmProductSvcBattery : l.tmProductSvcTire,
                    style: _h2,
                  ),
                  Text(
                    _battery
                        ? l.tmProductSvcBatteryBody
                        : l.tmProductSvcTireBody,
                    style: _body,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      TmButton(
                        label: l.tmProductSvcGo,
                        style: TmButtonStyle.dark,
                        expand: false,
                        onPressed: services,
                      ),
                      TmLink(label: l.tmProductSvcAll, onTap: services),
                    ],
                  ),
                  if (branchPic != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: AppNetworkImage(
                        url: branchPic,
                        width: double.infinity,
                        height: 175,
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            ProductReviews(key: _reviewsKey, product: p, size: _size),
            _gap,
            const TmFaq(gutter: 0),
            TmRecent(excludeId: p.id, gutter: 0),
          ],
        ),
      ),
    );
  }
}

/// Gallery thumbnail; [film] puts the round play mark of the web
/// `.thumbs .film` over it.
class _Thumb extends StatelessWidget {
  const _Thumb({
    required this.url,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.film = false,
  });
  final String? url;
  final String label;
  final VoidCallback onTap;
  final bool selected;
  final bool film;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    child: InkWell(
      onTap: onTap,
      child: Container(
        width: 47,
        height: 46,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(9),
          border: selected
              ? Border.all(color: AppColors.primary, width: 2)
              : Border.all(color: const Color(0xFFDDDDDD)),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            AppNetworkImage(url: url, fit: BoxFit.contain),
            if (film)
              const Center(
                child: CircleAvatar(
                  radius: 13,
                  backgroundColor: Color(0xCC0E0E0E),
                  child: Icon(Icons.play_arrow, color: Colors.white, size: 18),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// One same-size tyre that can be bought now (web `.alts > a`).
class _AltRow extends StatelessWidget {
  const _AltRow({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final o = product;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => GoRouter.maybeOf(context)?.push('/product/${o.id}'),
        child: Container(
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE7E6E2)),
          ),
          child: Row(
            children: [
              AppNetworkImage(
                url: productImage(o),
                width: 56,
                height: 56,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      o.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        height: 1.5,
                      ),
                    ),
                    LtrText(
                      '${productSize(o)}   ${productRating(o)}'.trim(),
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF5D5D5D),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                formatIqd(o.effective_price),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.stat);
  final (String, String) stat;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      LtrText(
        stat.$1,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
        ),
      ),
      Text(
        stat.$2,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 13, color: Color(0xFFEEEEEE)),
      ),
    ],
  );
}

/// Web `.bump`: the pressure-gauge add-on checkbox.
class _Bump extends StatelessWidget {
  const _Bump({
    required this.addon,
    required this.inCart,
    required this.checked,
    required this.onChanged,
  });
  final AddonProduct addon;
  final bool inCart;
  final bool checked;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    const bold = TextStyle(fontSize: 14, fontWeight: FontWeight.w600);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: MergeSemantics(
        child: InkWell(
          borderRadius: BorderRadius.circular(13),
          onTap: onChanged == null ? null : () => onChanged!(!checked),
          child: Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: checked ? AppColors.primarySubtle : null,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: AppColors.primary, width: 1.5),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: Checkbox(
                    value: checked,
                    activeColor: AppColors.ink,
                    onChanged: onChanged == null
                        ? null
                        : (v) => onChanged!(v ?? false),
                  ),
                ),
                const SizedBox(width: 8),
                if ((addon.image ?? '').isNotEmpty) ...[
                  AppNetworkImage(
                    url: addon.image,
                    width: 46,
                    height: 48,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        inCart ? l.tmProductGaugeInCart : l.tmProductGauge,
                        style: bold,
                      ),
                      inCart
                          ? Text(l.tmProductGaugeAdded, style: bold)
                          : Text('+ ${formatIqd(addon.price)}', style: bold),
                    ],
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

/// Web `#pin`: product, selection total, "buy now" (or the alert) and
/// WhatsApp, pinned above the safe area.
class _PinBar extends StatelessWidget {
  const _PinBar({
    required this.product,
    required this.size,
    required this.onProduct,
    required this.price,
    required this.action,
    required this.wa,
  });
  final Product product;
  final String size;
  final VoidCallback onProduct;

  /// (quantity line, amount) — null when the product cannot be bought.
  final (String, String)? price;
  final Widget action;
  final Widget wa;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFDDDDDD))),
        boxShadow: [
          BoxShadow(
            color: Color(0x11000000),
            blurRadius: 24,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 7),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: onProduct,
                child: Semantics(
                  button: true,
                  label: context.l10n.tmProductPinBack,
                  child: Row(
                    children: [
                      AppNetworkImage(
                        url: productImage(product),
                        width: 32,
                        height: 42,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            LtrText(
                              size,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF4F4F4F),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (price != null) ...[
                        const SizedBox(width: 8),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                price!.$1,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  price!.$2,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(child: action),
                  const SizedBox(width: 9),
                  Expanded(child: wa),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
