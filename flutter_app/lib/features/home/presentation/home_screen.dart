import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/device_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../../articles/data/articles_repository.dart';
import '../../product/models/product.dart';
import '../../settings/data/public_settings_repository.dart';
import '../models/home_res.dart';
import '../providers/home_provider.dart';
import 'home_sections.dart';

/// Tyres the home page offers (web `page.tsx`): featured first, then top
/// sellers, buyable tyres only, three at most.
List<Product> homeTyres(HomeRes home) {
  final seen = <int>{};
  return [
    for (final p in [...home.featured, ...home.top_sellers])
      if (seen.add(p.id) && p.type == 'tire' && canBuy(p)) p,
  ].take(3).toList();
}

/// Web home: first-order bar, hero + tyre finder, advantages, tyres in
/// stock, promo banners, articles, expert help, recently viewed, questions.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final home = ref.watch(homeProvider);
    final tyres = home.hasValue ? homeTyres(home.value!) : const <Product>[];

    return Scaffold(
      backgroundColor: AppColors.page,
      appBar: const TmAppBar(home: true),
      body: RefreshIndicator(
        onRefresh: () {
          ref
            ..invalidate(articlesProvider)
            ..invalidate(welcomeOfferProvider);
          return ref.refresh(homeProvider.future);
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverList.list(
              children: [
                const WelcomeBar(),
                const _Hero(),
                const AdvantagesRow(),
                if (home.isLoading && !home.hasValue)
                  const SkeletonList(
                    itemCount: 2,
                    itemHeight: 236,
                    shrinkWrap: true,
                  )
                else if (home.hasError && !home.hasValue)
                  SizedBox(
                    height: 260,
                    child: ErrorState(
                      message: errorMessage(home.error!),
                      onRetry: () => ref.invalidate(homeProvider),
                    ),
                  )
                else if (tyres.isNotEmpty) ...[
                  SectionHeader(
                    title: l.tmHomeAvailable,
                    actionLabel: l.tmHomeViewAll,
                    onAction: () =>
                        context.go('/store?filter_products_type=tire'),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.gutter,
                    ),
                    child: ProductGrid(products: tyres),
                  ),
                ],
                const SizedBox(height: 22),
                const PromoBanners(),
                const SizedBox(height: 4),
                const ArticlesSection(),
                const SizedBox(height: 8),
                const TalkPanel(),
                const TmRecent(),
                const TmFaq(),
                // room for the floating WhatsApp button
                const SizedBox(height: 90),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Ink hero with the shop picture on the far side, the headline, and the
/// finder panel overlapping its bottom edge by 59 px (web `.hero` + `.finder`).
class _Hero extends ConsumerWidget {
  const _Hero();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final width = MediaQuery.sizeOf(context).width;
    final scale = MediaQuery.textScalerOf(context);
    final h1 = (width * 0.068).clamp(24.0, 32.0);
    // eyebrow + two headline lines; fixed so the finder can overlap exactly
    final textHeight = scale.scale(12) * 1.5 + 5 + scale.scale(h1) * 1.35 * 2;
    final heroHeight = 22 + textHeight + 78;
    final image = ref.watch(publicSettingsProvider).value?.images['hero_image'];
    Widget bar() => Transform(
      transform: Matrix4.skewX(-0.36),
      child: Container(width: 4, height: 13, color: AppColors.primary),
    );
    final headline = TextStyle(
      fontSize: h1,
      height: 1.35,
      fontWeight: FontWeight.w700,
      color: Colors.white,
    );

    return Stack(
      children: [
        PositionedDirectional(
          top: 0,
          start: 0,
          end: 0,
          height: heroHeight,
          child: ColoredBox(
            color: AppColors.ink,
            child: Stack(
              children: [
                PositionedDirectional(
                  top: 0,
                  bottom: 0,
                  end: 0,
                  width: width * 0.78,
                  child: TmCover(
                    url: image,
                    asset: 'assets/images/tm_hero.jpg',
                  ),
                ),
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: AlignmentDirectional.centerEnd,
                        end: AlignmentDirectional.centerStart,
                        stops: [0.11, 0.36, 0.59],
                        colors: [
                          Color(0x11000000),
                          Color(0x440E0E0E),
                          AppColors.ink,
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            22,
            AppSpacing.gutter,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: textHeight + 19,
                child: Align(
                  alignment: AlignmentDirectional.topStart,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // decorative: always leans the same way
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                bar(),
                                const SizedBox(width: 5),
                                bar(),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            l.tmHomeEyebrow,
                            style: const TextStyle(
                              fontSize: 12,
                              height: 1.5,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(l.tmHomeTitle, maxLines: 1, style: headline),
                      Text(
                        l.tmHomeTitleEm,
                        maxLines: 1,
                        style: headline.copyWith(color: AppColors.primary),
                      ),
                    ],
                  ),
                ),
              ),
              const TyreFinder(),
            ],
          ),
        ),
      ],
    );
  }
}
