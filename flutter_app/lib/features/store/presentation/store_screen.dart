import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../data/store_repository.dart';
import '../providers/store_provider.dart';

String _trim(num n) => n == n.roundToDouble() ? '${n.round()}' : '$n';

/// Tyre size the store is filtered by (`205/55 R16`), or null.
String? storeSize(ProductFilters f) =>
    f.width == null || f.aspectRatio == null || f.rimDiameter == null
    ? null
    : '${_trim(f.width!)}/${_trim(f.aspectRatio!)} R${_trim(f.rimDiameter!)}';

/// Value of the web sort select: `stock` | `price` | `default`.
String storeSortValue(ProductFilters f) => f.extra.containsKey('in_stock')
    ? 'stock'
    : f.sort == 'price'
    ? 'price'
    : 'default';

/// [f] with the sort select set to [value]; like the web, "lowest price" and
/// "in stock only" replace each other and keep every other filter.
ProductFilters storeWithSort(ProductFilters f, String value) => ProductFilters(
  search: f.search,
  type: f.type,
  badge: f.badge,
  width: f.width,
  aspectRatio: f.aspectRatio,
  rimDiameter: f.rimDiameter,
  sort: value == 'price' ? 'price' : null,
  extra: {
    ...{...f.extra}..remove('in_stock'),
    if (value == 'stock') 'in_stock': '1',
  },
);

/// Web `/store` (`/offers` = the same list preset to `badge=special_offer`):
/// title with "change size", category chips, the sort / in-stock select and
/// a one-column product list that loads more while scrolling.
class StoreScreen extends ConsumerStatefulWidget {
  const StoreScreen({
    super.key,
    this.initialFilters = const ProductFilters(),
    this.isOffers = false,
  });

  final ProductFilters initialFilters;
  final bool isOffers;

  @override
  ConsumerState<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends ConsumerState<StoreScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(storeListProvider.notifier).reset(widget.initialFilters),
    );
  }

  @override
  void didUpdateWidget(StoreScreen old) {
    super.didUpdateWidget(old);
    // the finder / "my car" push new filters while the store is open
    if (widget.initialFilters.toQuery(1).toString() !=
        old.initialFilters.toQuery(1).toString()) {
      ref.read(storeListProvider.notifier).reset(widget.initialFilters);
    }
  }

  void _apply(ProductFilters f) =>
      ref.read(storeListProvider.notifier).applyFilters(f);

  bool _onScroll(ScrollNotification n) {
    if (n.depth == 0 && n.metrics.maxScrollExtent - n.metrics.pixels < 600) {
      ref.read(storeListProvider.notifier).loadMore();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final listState = ref.watch(storeListProvider);
    final filters = listState.value?.filters ?? widget.initialFilters;
    final size = storeSize(filters);
    final offers = filters.badge == 'special_offer';
    final inStockOnly = filters.extra.containsKey('in_stock');
    const h1 = TextStyle(
      fontSize: 26,
      fontWeight: FontWeight.w700,
      color: AppColors.ink,
      height: 1.3,
    );
    Widget chip(String label, bool on, ProductFilters to) => TmButton(
      label: label,
      expand: false,
      style: on ? TmButtonStyle.dark : TmButtonStyle.outline,
      onPressed: () => _apply(to),
    );

    return Scaffold(
      backgroundColor: AppColors.page,
      appBar: TmAppBar(title: widget.isOffers ? l.offers : l.store),
      body: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: RefreshIndicator(
          onRefresh: () =>
              ref.read(storeListProvider.notifier).applyFilters(filters),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.gutter,
                        18,
                        AppSpacing.gutter,
                        12,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: size == null
                                  ? Text(offers ? l.offers : l.store, style: h1)
                                  : Row(
                                      children: [
                                        Text(l.tmStoreTiresOf, style: h1),
                                        const SizedBox(width: 8),
                                        LtrText(size, style: h1),
                                      ],
                                    ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          TmLink(
                            label: l.tmStoreChangeSize,
                            onTap: () => context.go('/'),
                          ),
                        ],
                      ),
                    ),
                    ChipRow(
                      height: AppSpacing.buttonHeight,
                      children: [
                        // a size search lights no chip, like the web
                        chip(
                          l.all,
                          !offers && filters.type == null && size == null,
                          const ProductFilters(),
                        ),
                        chip(
                          l.tmStoreTires,
                          !offers && filters.type == 'tire',
                          const ProductFilters(type: 'tire'),
                        ),
                        chip(
                          l.tmStoreBatteries,
                          !offers && filters.type == 'battery',
                          const ProductFilters(type: 'battery'),
                        ),
                        chip(
                          l.offers,
                          offers,
                          const ProductFilters(badge: 'special_offer'),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.gutter,
                        8,
                        AppSpacing.gutter,
                        14,
                      ),
                      child: Semantics(
                        label: l.tmStoreSortLabel,
                        child: SizedBox(
                          width: 190,
                          child: WebDropdown<String>(
                            label: null,
                            placeholder: l.tmStoreSortLabel,
                            value: storeSortValue(filters),
                            items: [
                              for (final (v, t) in [
                                ('default', l.tmStoreSortDefault),
                                ('price', l.tmStoreSortPrice),
                                ('stock', l.tmStoreSortStock),
                              ])
                                DropdownMenuItem(value: v, child: Text(t)),
                            ],
                            onChanged: (v) =>
                                _apply(storeWithSort(filters, v ?? 'default')),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ...listState.when(
                loading: () => const [
                  SliverToBoxAdapter(
                    child: SkeletonList(
                      itemCount: 3,
                      itemHeight: 236,
                      shrinkWrap: true,
                    ),
                  ),
                ],
                error: (error, _) => [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: ErrorState(
                      message: errorMessage(error),
                      onRetry: () => _apply(filters),
                    ),
                  ),
                ],
                data: (state) => [
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.gutter,
                    ),
                    sliver: state.products.isEmpty
                        ? SliverToBoxAdapter(
                            child: TmPanel(
                              child: Column(
                                children: [
                                  Text(
                                    l.tmStoreEmpty,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                  const SizedBox(height: 12),
                                  TmButton(
                                    label: inStockOnly
                                        ? l.tmStoreShowAll
                                        : l.tmStoreBrowse,
                                    expand: false,
                                    onPressed: () => _apply(
                                      inStockOnly
                                          ? storeWithSort(filters, 'default')
                                          : const ProductFilters(),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : SliverProductGrid(products: state.products),
                  ),
                  SliverToBoxAdapter(
                    child: state.isLoadingMore
                        ? const SizedBox(
                            height: 72,
                            child: Center(
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : state.hasMore
                        ? const SizedBox(height: 72)
                        : const TmRecent(),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 90)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
