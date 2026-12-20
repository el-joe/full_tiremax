import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/device_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../../articles/data/articles_repository.dart';
import '../../cart/providers/cart_provider.dart';
import '../../settings/data/public_settings_repository.dart';

const _ink = TextStyle(color: AppColors.ink);

/// API image with a bundled fallback (uploads are AVIF, which older phones
/// cannot decode): the asset shows while loading, on error and without a url.
class TmCover extends StatelessWidget {
  const TmCover({super.key, required this.url, required this.asset});

  final String? url;
  final String asset;

  @override
  Widget build(BuildContext context) {
    final fallback = Image.asset(asset, fit: BoxFit.cover);
    return url == null || url!.isEmpty
        ? fallback
        : CachedNetworkImage(
            imageUrl: appImageUrl(url!),
            fit: BoxFit.cover,
            placeholder: (_, _) => fallback,
            errorWidget: (_, _, _) => fallback,
          );
  }
}

// ── First-order bar (web `WelcomeBar`, home only) ──

/// Yellow bar: activate / remove the first-order code, or dismiss the bar.
class WelcomeBar extends ConsumerWidget {
  const WelcomeBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final welcome = ref.watch(welcomeOfferProvider).value;
    final active = welcome != null && ref.watch(couponProvider) == welcome.code;
    final hidden = ref.watch(welcomeHiddenProvider);
    if (welcome == null || !welcome.eligible || (hidden && !active)) {
      return const SizedBox.shrink();
    }
    final percent = welcome.discountPercent;
    const style = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      color: AppColors.ink,
    );
    return Container(
      color: AppColors.primary,
      constraints: const BoxConstraints(minHeight: 38),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      alignment: Alignment.center,
      // one line on every phone: the sentence shrinks before it wraps
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${active ? l.tmHomeWelcomeActive(percent) : l.tmHomeWelcome(percent)} · ${welcome.code}',
                style: style,
              ),
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: () {
              if (active) {
                ref.read(cartProvider.notifier).removeOffer();
              } else {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(content: Text(l.tmHomeWelcomeActivated(percent))),
                  );
              }
              ref
                  .read(couponProvider.notifier)
                  .set(active ? null : welcome.code);
              ref.read(welcomeHiddenProvider.notifier).set(active);
            },
            child: Container(
              constraints: const BoxConstraints(minHeight: 38),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                active ? l.tmHomeWelcomeRemove : l.tmHomeWelcomeActivate,
                style: style.copyWith(
                  decoration: TextDecoration.underline,
                  decorationColor: AppColors.ink,
                ),
              ),
            ),
          ),
          if (!active)
            Semantics(
              button: true,
              label: l.tmHomeWelcomeDismiss,
              child: InkWell(
                onTap: () => ref.read(welcomeHiddenProvider.notifier).set(true),
                child: const SizedBox(
                  width: 38,
                  height: 38,
                  child: Center(
                    child: TmIcon(
                      TmIcons.close,
                      size: 16,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Tyre finder (web `Finder`) ──

/// `205/55 R16` → `[205, 55, 16]` as text (empty when it is not a size).
List<String> sizeParts(String? size) {
  final m = RegExp(r'\d+(\.\d+)?')
      .allMatches(size ?? '')
      .map((e) => e.group(0)!)
      .take(3)
      .toList();
  return m.length == 3 ? m : const [];
}

/// Web cascade rule: keep everything before [idx], take [val] at [idx] and
/// the first existing combination for the rest.
List<String> resizeSize(
  List<List<String>> sizes,
  List<String> chosen,
  int idx,
  String val,
) => sizes.firstWhere(
  (s) => s[idx] == val && s.take(idx).join(',') == chosen.take(idx).join(','),
  orElse: () => chosen,
);

/// Values of dimension [n] (0 width, 1 profile, 2 rim) that exist for the
/// dimensions chosen before it.
List<String> sizeOptions(
  List<List<String>> sizes,
  List<String> chosen,
  int n,
) => {
  for (final s in sizes)
    if ((n == 0 || s[0] == chosen[0]) && (n != 2 || s[1] == chosen[1])) s[n],
}.toList();

/// White panel over the hero: "by size" / "by vehicle" tabs, the size guide
/// link and the form of the chosen tab.
class TyreFinder extends ConsumerStatefulWidget {
  const TyreFinder({super.key});

  @override
  ConsumerState<TyreFinder> createState() => _TyreFinderState();
}

class _TyreFinderState extends ConsumerState<TyreFinder> {
  bool _byVehicle = false;
  List<String>? _picked;

  void _guide() {
    final l = context.l10n;
    showTmSheet<void>(
      context,
      title: l.tmHomeGuideTitle,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TmPanel(
            child: Center(
              child: LtrText(
                '205 / 55 R16 · 91V',
                style: _ink.copyWith(fontSize: 20, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l.tmHomeGuideBody,
            style: _ink.copyWith(fontSize: 16, height: 1.6),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget tab(String label, TmIcons icon, bool vehicle) {
      final on = _byVehicle == vehicle;
      return Flexible(
        child: InkWell(
          borderRadius: BorderRadius.circular(9),
          onTap: () => setState(() => _byVehicle = vehicle),
          child: Container(
            constraints: const BoxConstraints(minHeight: 40),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            decoration: BoxDecoration(
              color: on ? AppColors.ink : null,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // narrow phones drop the tab icons, like the web
                if (MediaQuery.sizeOf(context).width > 380) ...[
                  TmIcon(
                    icon,
                    size: 19,
                    color: on ? Colors.white : const Color(0xFF505050),
                  ),
                  const SizedBox(width: 5),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: on ? Colors.white : const Color(0xFF505050),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0B000000),
            blurRadius: 22,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                flex: 2,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: AppColors.tabsTrack,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        tab(l.tmHomeBySize, TmIcons.wheel, false),
                        const SizedBox(width: 1),
                        tab(l.tmHomeByVehicle, TmIcons.car, true),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // shrinks instead of pushing the tabs out on narrow phones
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: TmLink(
                    label: l.tmHomeWhere,
                    fontSize: 13,
                    onTap: _guide,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (_byVehicle) const TmVehicleForm() else _bySize(context),
        ],
      ),
    );
  }

  Widget _bySize(BuildContext context) {
    final l = context.l10n;
    final async = ref.watch(tyreSizesProvider);
    final sizes = [
      for (final s in async.value ?? const <String>[])
        if (sizeParts(s).isNotEmpty) sizeParts(s),
    ];
    bool has(List<String> s) =>
        s.isNotEmpty && sizes.any((x) => x.join(',') == s.join(','));
    // the saved car's size is the starting point, else the first size
    final car = sizeParts(ref.watch(myCarProvider)?.size);
    final chosen =
        _picked ??
        (has(car) ? car : (sizes.isEmpty ? const ['', '', ''] : sizes.first));
    final labels = [l.tmHomeWidth, l.tmHomeRatio, l.tmHomeRim];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var n = 0; n < 3; n++) ...[
              if (n > 0) const SizedBox(width: 8),
              Expanded(
                child: WebDropdown<String>(
                  label: labels[n],
                  placeholder: '',
                  isLoading: async.isLoading,
                  value: chosen[n].isEmpty ? null : chosen[n],
                  items: [
                    for (final v in sizeOptions(sizes, chosen, n))
                      DropdownMenuItem(
                        value: v,
                        child: LtrText(n == 2 ? 'R$v' : v),
                      ),
                  ],
                  onChanged: (v) => setState(
                    () => _picked = resizeSize(sizes, chosen, n, v ?? ''),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 12),
        TmButton(
          label: l.tmHomeSearch,
          icon: TmIcons.search,
          height: 48,
          fontSize: 16,
          onPressed: chosen[0].isEmpty
              ? null
              : () => goToStoreForSize(
                  context,
                  '${chosen[0]}/${chosen[1]} R${chosen[2]}',
                ),
        ),
      ],
    );
  }
}

// ── Advantages, promos ──

/// Three reassurance points under the finder (web `.advantages`).
class AdvantagesRow extends StatelessWidget {
  const AdvantagesRow({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final items = [
      (TmIcons.truck, l.tmHomeAdvDelivery),
      (TmIcons.wheel, l.tmHomeAdvFit),
      (TmIcons.shield, l.tmHomeAdvWarranty),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        21,
        AppSpacing.gutter,
        10,
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            for (final (i, (icon, label)) in items.indexed) ...[
              if (i > 0)
                const VerticalDivider(width: 1, color: Color(0xFFD5D5D2)),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TmIcon(icon, size: 25, color: AppColors.ink),
                      const SizedBox(height: 5),
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        style: _ink.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Two picture banners (web `.promos`): fitting at the branch, batteries.
class PromoBanners extends ConsumerWidget {
  const PromoBanners({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final images = ref.watch(publicSettingsProvider).value?.images ?? const {};
    Widget promo(
      String? url,
      String asset,
      String title,
      String cta,
      VoidCallback onTap,
    ) => ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        children: [
          Positioned.fill(
            child: TmCover(url: url, asset: asset),
          ),
          // dark under the text, clear on the far side
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.centerEnd,
                  end: AlignmentDirectional.centerStart,
                  colors: [Colors.transparent, Color(0xDD000000)],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                TmButton(label: cta, expand: false, onPressed: onTap),
              ],
            ),
          ),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          promo(
            images['service_image_tire'],
            'assets/images/tireInstallationBg.jpg',
            l.tmHomePromoFit,
            l.tmHomePromoFitCta,
            () => context.go('/services'),
          ),
          const SizedBox(height: 18),
          promo(
            images['service_image_battery'],
            'assets/images/battaryInstallationBg.jpg',
            l.tmHomePromoBattery,
            l.tmHomePromoBatteryCta,
            () => context.go('/store?filter_products_type=battery'),
          ),
        ],
      ),
    );
  }
}

// ── Articles ──

/// Fallback cover for articles without one.
const articleCoverAsset = 'assets/images/article_cover.webp';

/// Article card (web `.reads`): cover, tag and title; opens the article.
class ArticleCard extends StatelessWidget {
  const ArticleCard({super.key, required this.article});

  final Article article;

  @override
  Widget build(BuildContext context) {
    return TmPanel(
      padding: const EdgeInsets.all(13),
      onTap: () =>
          context.push('/articles/${Uri.encodeComponent(article.slug)}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.button),
            child: SizedBox(
              height: 156,
              child: TmCover(url: article.cover, asset: articleCoverAsset),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.tmHomeArticleTag,
            style: const TextStyle(fontSize: 13, color: Color(0xFF695017)),
          ),
          const SizedBox(height: 2),
          Text(
            article.title,
            style: _ink.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// "دليل تاير ماكس": the three latest articles.
class ArticlesSection extends ConsumerWidget {
  const ArticlesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final items = ref.watch(articlesProvider).value ?? const <Article>[];
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: l.tmHomeGuide,
          actionLabel: l.tmHomeAllArticles,
          onAction: () => context.push('/articles'),
        ),
        for (final a in items.take(3))
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              0,
              AppSpacing.gutter,
              13,
            ),
            child: ArticleCard(article: a),
          ),
      ],
    );
  }
}

// ── Talk to an expert, recently viewed, questions ──

/// "تريد نساعدك بالاختيار؟" panel with the WhatsApp help button.
class TalkPanel extends StatelessWidget {
  const TalkPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return TmPanel(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
      child: Column(
        children: [
          Text(
            l.tmHomeTalkTitle,
            textAlign: TextAlign.center,
            style: _ink.copyWith(fontSize: 21, fontWeight: FontWeight.w700),
          ),
          Text(
            l.tmHomeTalkBody,
            textAlign: TextAlign.center,
            style: _ink.copyWith(fontSize: 16, height: 1.6),
          ),
          const SizedBox(height: 12),
          TmButton(
            label: l.tmHomeTalkCta,
            style: TmButtonStyle.whatsapp,
            expand: false,
            onPressed: () => showWhatsAppHelp(context),
          ),
        ],
      ),
    );
  }
}
