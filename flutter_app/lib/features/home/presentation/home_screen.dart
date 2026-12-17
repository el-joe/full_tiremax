import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../../notifications/providers/notifications_provider.dart';
import '../../product/models/product.dart';
import '../../store/data/store_repository.dart';
import '../../store/presentation/widgets/tabs_filter_by.dart';
import '../data/home_repository.dart';
import '../models/home_res.dart';
import '../../articles/data/articles_repository.dart';
import 'home_sections.dart';
import '../providers/home_provider.dart';

/// Mobile Home: compact app bar (favorites + notifications with unread
/// badge) with a search bar that opens Store, one vehicle/size finder card,
/// category/brand chips, Offers + Recommended carousels, a single promo banner
/// and quick actions. Fetches `GET /home`.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeAsync = ref.watch(homeProvider);
    final unread = ref.watch(unreadCountProvider).value ?? 0;
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: AppColors.page,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: RefreshIndicator(
          onRefresh: () {
            ref
              ..invalidate(siteReviewsProvider)
              ..invalidate(articlesProvider);
            return ref.refresh(homeProvider.future);
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // One sliver so the finder card paints over the header's
              // rounded bottom edge (earlier slivers paint on top).
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    _HomeHeader(
                      title: l10n.homeHeadline,
                      caption: l10n.homeWelcome,
                      unread: unread,
                      searchHint: l10n.searchPlaceholder,
                      notificationsLabel: l10n.notifications,
                    ),
                    Transform.translate(
                      offset: const Offset(0, -40),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.gutter,
                        ),
                        child: _FinderCard(),
                      ),
                    ),
                  ],
                ),
              ),
              ...homeAsync.when(
                data: (home) => _content(context, home),
                loading: () => const [_HomeSkeleton()],
                error: (error, _) => [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: ErrorState(
                      message: errorMessage(error),
                      onRetry: () => ref.invalidate(homeProvider),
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

  List<Widget> _content(BuildContext context, HomeRes home) {
    final l10n = context.l10n;
    final offerIds = home.offers.map((p) => p.id).toSet();
    // A product can only own one Hero tag per screen.
    final recommended = home.featured
        .where((p) => !offerIds.contains(p.id))
        .toList();

    return [
      const SliverToBoxAdapter(child: _CategoryTiles()),
      const SliverToBoxAdapter(child: AnnouncementStrip()),
      const SliverToBoxAdapter(child: _PromoBanner()),
      if (home.offers.isNotEmpty)
        SliverToBoxAdapter(
          child: _Carousel(
            title: l10n.recommendedOffersForYou,
            products: home.offers,
            onSeeAll: () =>
                context.go('/store?filter_products_badge=special_offer'),
          ),
        ),
      if (recommended.isNotEmpty)
        SliverToBoxAdapter(
          child: _Carousel(
            title: l10n.recommendedTiresForYou,
            products: recommended,
            onSeeAll: () => context.go('/store?filter_products_type=tire'),
          ),
        ),
      const SliverToBoxAdapter(child: _BookServiceCard()),
      const SliverToBoxAdapter(child: _TrackOrderTile()),
      // Website home sections, in web order (frontend/app/[locale]/page.tsx).
      SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSpacing.xl),
            const ServicesGridSection(),
            const SizedBox(height: AppSpacing.xl),
            const WhyUsSection(),
            const WhyTiremaxPointsSection(),
            BrandsStripSection(brands: home.brands),
            const InstallmentBannerSection(),
            HotOffersSection(products: home.hot_offers),
            if (home.top_sellers.isNotEmpty)
              _Carousel(
                title: l10n.bestSellers,
                products: home.top_sellers,
                heroPrefix: 'best',
                onSeeAll: () =>
                    context.go('/store?filter_products_badge=best_seller'),
              ),
            const ServicesShowcaseSection(),
            const BranchesSection(),
            const SiteReviewsSection(),
            const ArticlesSection(),
            const SizedBox(height: AppSpacing.xl),
            const ContactInfoSection(),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    ];
  }
}

/// Home header: dark chrome block with a 28px rounded bottom holding the
/// logo, notifications (unread badge) + language toggle, a greeting and a
/// search field that opens Store. Bottom padding leaves room for the
/// overlapping finder card.
class _HomeHeader extends ConsumerWidget {
  const _HomeHeader({
    required this.title,
    required this.caption,
    required this.unread,
    required this.searchHint,
    required this.notificationsLabel,
  });

  final String title;
  final String caption;
  final int unread;
  final String searchHint;
  final String notificationsLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final top = MediaQuery.paddingOf(context).top;
    final isAr = ref.watch(localeProvider).languageCode == 'ar';
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        top + AppSpacing.sm,
        AppSpacing.gutter,
        56,
      ),
      decoration: const BoxDecoration(
        color: AppColors.chrome,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  'assets/images/logo.jpg',
                  height: 40,
                  semanticLabel: 'TireMax',
                ),
              ),
              const Spacer(),
              _ChromeIconButton(
                tooltip: context.l10n.profileLanguage,
                onTap: () => ref
                    .read(localeProvider.notifier)
                    .setLocale(Locale(isAr ? 'en' : 'ar')),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.language_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isAr ? 'EN' : 'ع',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              _ChromeIconButton(
                tooltip: notificationsLabel,
                onTap: () => context.push('/notifications'),
                child: Badge(
                  isLabelVisible: unread > 0,
                  backgroundColor: AppColors.primary,
                  textColor: AppColors.onPrimary,
                  label: Text(unread > 99 ? '99+' : '$unread'),
                  child: const Icon(
                    Icons.notifications_none_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            caption,
            style: AppTextStyles.body.copyWith(color: AppColors.gray5),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.title.copyWith(
              color: AppColors.foregroundDark,
              fontWeight: FontWeight.w800,
              fontSize: 21,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _SearchBar(hint: searchHint, onTap: () => context.go('/store')),
        ],
      ),
    );
  }
}

/// 40px rounded control on the dark chrome (ink-2 fill).
class _ChromeIconButton extends StatelessWidget {
  const _ChromeIconButton({
    required this.tooltip,
    required this.onTap,
    required this.child,
  });

  final String tooltip;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Center(widthFactor: 1, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.hint, required this.onTap});

  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: hint,
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadii.xl),
          onTap: onTap,
          child: SizedBox(
            height: 48,
            child: Row(
              children: [
                const SizedBox(width: AppSpacing.lg),
                const Icon(
                  Icons.search_rounded,
                  color: AppColors.gray2,
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    hint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body.copyWith(color: AppColors.gray2),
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

class _FinderCard extends StatefulWidget {
  const _FinderCard();

  @override
  State<_FinderCard> createState() => _FinderCardState();
}

class _FinderCardState extends State<_FinderCard> {
  ProductFilters _filters = const ProductFilters();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadii.xxl),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F000000),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.primarySubtle,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.search_rounded,
                  size: 18,
                  color: AppColors.onPrimary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  context.l10n.findYourTireNow,
                  style: AppTextStyles.section.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          TabsFilterBy(
            filters: _filters,
            onChanged: (f) => setState(() => _filters = f),
            submitLabel: context.l10n.findYourTireNow,
            onSubmit: () => context.go('/store', extra: _filters),
          ),
        ],
      ),
    );
  }
}

/// Horizontal product carousel with a section header.
class _Carousel extends StatelessWidget {
  const _Carousel({
    required this.title,
    required this.products,
    required this.onSeeAll,
    this.heroPrefix,
  });

  final String title;
  final List<Product> products;
  final VoidCallback onSeeAll;

  /// Set when the products may also appear in another carousel on the screen
  /// (a Hero tag must be unique per screen).
  final String? heroPrefix;

  static const double _cardWidth = 164;

  @override
  Widget build(BuildContext context) {
    final height = productCardExtent(context, _cardWidth) + AppSpacing.sm;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: title,
            actionLabel: context.l10n.showAll,
            onAction: onSeeAll,
          ),
          SizedBox(
            height: height,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                0,
                AppSpacing.gutter,
                AppSpacing.sm,
              ),
              itemCount: products.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
              itemBuilder: (_, i) => SizedBox(
                width: _cardWidth,
                child: ProductCard(
                  product: products[i],
                  heroTag: heroPrefix == null
                      ? null
                      : '$heroPrefix-${products[i].id}',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 4 category tiles: Tires, Batteries, Services, Offers.
class _CategoryTiles extends StatelessWidget {
  const _CategoryTiles();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget tile(
      IconData icon,
      String label,
      VoidCallback onTap, {
      bool hot = false,
    }) => Expanded(
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: hot ? AppColors.errorSubtle : AppColors.primarySubtle,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 22,
                color: hot ? AppColors.error : AppColors.onPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              label,
              maxLines: 1,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.label.copyWith(fontSize: 12),
            ),
          ],
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        0,
        AppSpacing.gutter,
        0,
      ),
      child: Row(
        children: [
          tile(
            Icons.tire_repair_rounded,
            l10n.tires,
            () =>
                context.go('/store', extra: const ProductFilters(type: 'tire')),
          ),
          const SizedBox(width: AppSpacing.md),
          tile(
            Icons.battery_charging_full_rounded,
            l10n.batteries,
            () => context.go(
              '/store',
              extra: const ProductFilters(type: 'battery'),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          tile(
            Icons.build_outlined,
            l10n.navServices,
            () => context.go('/services'),
          ),
          const SizedBox(width: AppSpacing.md),
          tile(
            Icons.local_offer_outlined,
            l10n.homeOffers,
            () => context.go('/store?filter_products_badge=special_offer'),
            hot: true,
          ),
        ],
      ),
    );
  }
}

/// Yellow "Free installation" promo that opens Services.
class _PromoBanner extends StatelessWidget {
  const _PromoBanner();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.lg,
        AppSpacing.gutter,
        0,
      ),
      child: Material(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.go('/services'),
          child: Stack(
            children: [
              PositionedDirectional(
                end: -30,
                top: -40,
                child: Container(
                  width: 170,
                  height: 170,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.chrome,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Text(
                              l10n.homeLimitedTime,
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            l10n.freeInstallation,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: AppColors.onPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.homeFreeInstallDesc,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(
                              fontSize: 13,
                              color: const Color(0xFF3F2E00),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Container(
                      width: 84,
                      height: 84,
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: AppShadows.card,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          'assets/images/product-placeholder.jpg',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dark "Book a service" card with a background photo and a yellow CTA.
class _BookServiceCard extends StatelessWidget {
  const _BookServiceCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.xl,
        AppSpacing.gutter,
        0,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: ColoredBox(
          color: AppColors.chrome,
          child: Stack(
            children: [
              PositionedDirectional(
                top: 0,
                bottom: 0,
                end: 0,
                width: 210,
                child: Opacity(
                  opacity: 0.55,
                  child: Image.asset(
                    'assets/images/battaryInstallationBg.jpg',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: rtl ? Alignment.centerRight : Alignment.centerLeft,
                      end: rtl ? Alignment.centerLeft : Alignment.centerRight,
                      colors: const [
                        AppColors.chrome,
                        AppColors.chrome,
                        Color(0x000E0E0E),
                      ],
                      stops: const [0, 0.45, 1],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Text(
                        l10n.homeBookInMinute,
                        style: const TextStyle(
                          color: AppColors.onPrimary,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      l10n.homeBookServiceTitle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    FractionallySizedBox(
                      widthFactor: 0.7,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        l10n.homeBookServiceDesc,
                        style: AppTextStyles.caption.copyWith(
                          fontSize: 13,
                          color: AppColors.gray5,
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    SizedBox(
                      height: 44,
                      child: ElevatedButton.icon(
                        onPressed: () => context.push('/reservation'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(44, 44),
                          elevation: 0,
                          foregroundColor: AppColors.onPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(
                          Icons.event_available_rounded,
                          size: 20,
                        ),
                        label: Text(l10n.bookServiceNow),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Track your order" row.
class _TrackOrderTile extends StatelessWidget {
  const _TrackOrderTile();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.md,
        AppSpacing.gutter,
        0,
      ),
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        onTap: () => context.push('/track-order'),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primarySubtle,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.local_shipping_outlined,
                size: 20,
                color: AppColors.onPrimary,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.trackOrder,
                    style: AppTextStyles.bodyStrong.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(l10n.homeTrackOrderDesc, style: AppTextStyles.caption),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.gray2),
          ],
        ),
      ),
    );
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    final cardHeight = productCardExtent(context, 164);
    return SliverPadding(
      padding: const EdgeInsets.all(AppSpacing.gutter),
      sliver: SliverList(
        delegate: SliverChildListDelegate([
          const ShimmerBox(height: 28, width: 220),
          const SizedBox(height: AppSpacing.lg),
          const ShimmerBox(
            height: 180,
            width: double.infinity,
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
          const SizedBox(height: AppSpacing.lg),
          const ShimmerBox(
            height: 40,
            width: double.infinity,
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: ShimmerBox(
                  height: cardHeight,
                  borderRadius: const BorderRadius.all(Radius.circular(16)),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: ShimmerBox(
                  height: cardHeight,
                  borderRadius: const BorderRadius.all(Radius.circular(16)),
                ),
              ),
            ],
          ),
        ]),
      ),
    );
  }
}
