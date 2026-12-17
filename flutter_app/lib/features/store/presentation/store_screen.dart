import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../compare/providers/compare_provider.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../data/store_repository.dart';
import '../providers/store_provider.dart';
import 'filter_sheet.dart';

/// Store / Offers screen. `/offers` is the same catalog preset to
/// `badge=special_offer`. Large-title app bar with search + filter button
/// (active-count badge), sticky All/Tires/Batteries chips, result count and a
/// lazy 2-column grid with pull-to-refresh and infinite-scroll pagination.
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
  late final TextEditingController _search;

  @override
  void initState() {
    super.initState();
    _search = TextEditingController(text: widget.initialFilters.search ?? '');
    Future.microtask(
      () => ref.read(storeListProvider.notifier).reset(widget.initialFilters),
    );
  }

  @override
  void didUpdateWidget(StoreScreen old) {
    super.didUpdateWidget(old);
    if (widget.isOffers != old.isOffers ||
        widget.initialFilters.toQuery(1).toString() !=
            old.initialFilters.toQuery(1).toString()) {
      _search.text = widget.initialFilters.search ?? '';
      ref.read(storeListProvider.notifier).reset(widget.initialFilters);
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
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
    final l10n = context.l10n;
    final listState = ref.watch(storeListProvider);
    final filters = listState.value?.filters ?? widget.initialFilters;
    final activeCount = activeFilterCount(
      filters,
      ignoreBadge: widget.isOffers,
    );

    return Scaffold(
      backgroundColor: AppColors.page,
      body: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: RefreshIndicator(
          onRefresh: () =>
              ref.read(storeListProvider.notifier).applyFilters(filters),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverAppBar(
                pinned: true,
                backgroundColor: AppColors.chrome,
                foregroundColor: Colors.white,
                systemOverlayStyle: SystemUiOverlayStyle.light,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(28),
                  ),
                ),
                surfaceTintColor: Colors.transparent,
                scrolledUnderElevation: 0,
                centerTitle: false,
                toolbarHeight: 64,
                automaticallyImplyLeading: false,
                leadingWidth: Navigator.of(context).canPop() ? 64 : 0,
                leading: Navigator.of(context).canPop()
                    ? const Padding(
                        padding: EdgeInsetsDirectional.only(
                          start: AppSpacing.gutter,
                        ),
                        child: Center(child: AppBackButton()),
                      )
                    : null,
                titleSpacing: Navigator.of(context).canPop()
                    ? 4
                    : AppSpacing.gutter,
                title: Text(
                  widget.isOffers ? l10n.offers : l10n.store,
                  style: AppTextStyles.display.copyWith(color: Colors.white),
                ),
                actions: [
                  Badge(
                    isLabelVisible: ref.watch(compareProvider).isNotEmpty,
                    label: Text('${ref.watch(compareProvider).length}'),
                    child: IconButton.filled(
                      tooltip: l10n.compareTitle,
                      onPressed: () => context.push('/compare'),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.cardDark,
                        foregroundColor: AppColors.foregroundDark,
                      ),
                      icon: const Icon(Icons.compare_arrows_rounded),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(68),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.gutter,
                      0,
                      AppSpacing.gutter,
                      AppSpacing.lg,
                    ),
                    child: _searchRow(filters, activeCount),
                  ),
                ),
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: _ChipsHeader(
                  child: ChipRow(
                    children: [
                      AppChip(
                        label: l10n.all,
                        selected: filters.type == null,
                        onTap: () => _apply(filters.copyWith(clearType: true)),
                      ),
                      AppChip(
                        label: l10n.tires,
                        selected: filters.type == 'tire',
                        onTap: () => _apply(filters.copyWith(type: 'tire')),
                      ),
                      AppChip(
                        label: l10n.batteries,
                        selected: filters.type == 'battery',
                        onTap: () => _apply(filters.copyWith(type: 'battery')),
                      ),
                    ],
                  ),
                ),
              ),
              ...listState.when(
                loading: () => [const _GridSkeleton()],
                error: (error, _) => [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: ErrorState(
                      message: errorMessage(error),
                      onRetry: () => ref.invalidate(storeListProvider),
                    ),
                  ),
                ],
                data: (state) => state.products.isEmpty
                    ? [
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: EmptyState(
                            icon: Icons.search_off,
                            title: l10n.noProducts,
                            actionLabel: l10n.clearFilters,
                            onAction: () {
                              _search.clear();
                              _apply(const ProductFilters());
                            },
                          ),
                        ),
                      ]
                    : [
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.gutter,
                              AppSpacing.xs,
                              AppSpacing.gutter,
                              AppSpacing.sm,
                            ),
                            child: Text(
                              l10n.resultsCount(state.total),
                              style: AppTextStyles.caption,
                            ),
                          ),
                        ),
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.gutter,
                          ),
                          sliver: SliverProductGrid(products: state.products),
                        ),
                        SliverToBoxAdapter(
                          child: SizedBox(
                            height: 72,
                            child: state.isLoadingMore
                                ? const Center(
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : null,
                          ),
                        ),
                      ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _searchRow(ProductFilters filters, int activeCount) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 48,
            child: TextField(
              controller: _search,
              style: AppTextStyles.body,
              textInputAction: TextInputAction.search,
              onChanged: (_) => setState(() {}),
              onSubmitted: (v) =>
                  _apply(filters.copyWith(search: v, clearSearch: v.isEmpty)),
              decoration: InputDecoration(
                hintText: context.l10n.searchPlaceholder,
                hintStyle: AppTextStyles.body.copyWith(color: AppColors.gray2),
                filled: true,
                fillColor: AppColors.card,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  size: 20,
                  color: AppColors.gray2,
                ),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(
                          Icons.close,
                          size: 18,
                          color: AppColors.gray2,
                        ),
                        onPressed: () {
                          _search.clear();
                          setState(() {});
                          _apply(filters.copyWith(clearSearch: true));
                        },
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.xl),
                  borderSide: const BorderSide(color: AppColors.gray),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.xl),
                  borderSide: const BorderSide(color: AppColors.gray),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.xl),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 2,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Semantics(
          button: true,
          label: context.l10n.filters,
          child: Material(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(AppRadii.xl),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadii.xl),
              onTap: () =>
                  showAppBottomSheet<void>(context, (_) => const FilterSheet()),
              child: SizedBox(
                width: 48,
                height: 48,
                child: Center(
                  child: Badge(
                    isLabelVisible: activeCount > 0,
                    backgroundColor: AppColors.error,
                    textColor: Colors.white,
                    label: Text('$activeCount'),
                    child: const Icon(
                      Icons.tune_rounded,
                      color: AppColors.onPrimary,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ChipsHeader extends SliverPersistentHeaderDelegate {
  _ChipsHeader({required this.child});

  final Widget child;

  static const double _height = 56;

  @override
  double get minExtent => _height;
  @override
  double get maxExtent => _height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: AppColors.page,
      alignment: Alignment.center,
      child: child,
    );
  }

  @override
  bool shouldRebuild(covariant _ChipsHeader old) => true;
}

class _GridSkeleton extends StatelessWidget {
  const _GridSkeleton();

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.all(AppSpacing.gutter),
      sliver: SliverLayoutBuilder(
        builder: (context, c) {
          const gap = AppSpacing.md;
          final h = productCardExtent(context, (c.crossAxisExtent - gap) / 2);
          return SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: gap,
              crossAxisSpacing: gap,
              mainAxisExtent: h,
            ),
            delegate: SliverChildBuilderDelegate(
              (_, _) => const ShimmerBox(
                borderRadius: BorderRadius.all(Radius.circular(16)),
              ),
              childCount: 6,
            ),
          );
        },
      ),
    );
  }
}
