import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/network/api_exception.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../../services/presentation/service_detail_screen.dart' show VideoTile;
import '../../services/presentation/tm_page_bits.dart';
import '../../store/data/store_repository.dart';
import '../data/articles_repository.dart';

const _cover = 'assets/images/article_cover.webp';

String? _cat(AppLocalizations l, String? c) => switch (c) {
  'tires' => l.tmPagesArticlesCatTires,
  'batteries' => l.tmPagesArticlesCatBatteries,
  'guide' => l.tmPagesArticlesCatGuide,
  _ => null,
};

/// Web `/articles`: the newest article as the dark cover, the rest as cards.
class ArticlesScreen extends ConsumerWidget {
  const ArticlesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final async = ref.watch(articlesProvider);
    final items = async.value ?? const <Article>[];
    void open(Article a) => context.push('/articles/${a.slug}');
    return TmPage(
      title: l.tmPagesArticlesTitle,
      onRefresh: () => ref.refresh(articlesProvider.future),
      children: [
        if (async.isLoading && items.isEmpty)
          const SkeletonList(itemCount: 2, itemHeight: 300, shrinkWrap: true)
        else if (async.hasError && items.isEmpty)
          ErrorState(
            message: errorMessage(async.error!),
            onRetry: () => ref.invalidate(articlesProvider),
          )
        else if (items.isEmpty)
          TmPanel(
            child: Text(
              l.tmPagesArticlesEmpty,
              style: tmBody,
              textAlign: TextAlign.center,
            ),
          )
        else ...[
          InfCover(
            label: l.tmPagesArticlesLabel,
            title: items.first.title,
            desc: items.first.excerpt,
            imageUrl: items.first.cover,
            asset: _cover,
            action: TmButton(
              label: l.tmPagesArticlesReadGuide,
              onPressed: () => open(items.first),
            ),
          ),
          for (final a in items.skip(1))
            TmPanel(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  InfImage(
                    url: a.cover,
                    asset: _cover,
                    height: 200,
                    radius: 12,
                  ),
                  const SizedBox(height: 12),
                  if (_cat(l, a.category) != null) ...[
                    Text(
                      _cat(l, a.category)!,
                      style: tmBody.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                  ],
                  Text(a.title, style: tmH2),
                  if (a.excerpt != null) ...[
                    const SizedBox(height: 12),
                    Text(a.excerpt!, style: tmBody),
                  ],
                  const SizedBox(height: 12),
                  TmButton(
                    label: l.tmPagesArticlesRead,
                    style: TmButtonStyle.dark,
                    onPressed: () => open(a),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

/// Admin body is plain text; a line starting with `## ` opens a titled
/// section (web article page). Returns (heading, text) pairs.
List<(String, String)> articleSections(String body) {
  final parts = body.split(RegExp(r'^## ', multiLine: true));
  return [
    for (final (i, x) in parts.indexed)
      if (i == 0)
        ('', x.trim())
      else
        (x.split('\n').first.trim(), x.split('\n').skip(1).join('\n').trim()),
  ].where((s) => s.$1.isNotEmpty || s.$2.isNotEmpty).toList();
}

/// Web `/articles/[slug]`: cover, video, titled sections, shop / ask buttons.
class ArticleDetailScreen extends ConsumerWidget {
  const ArticleDetailScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final async = ref.watch(articleProvider(slug));
    final a = async.value;
    if (a == null) {
      return TmPage(
        title: l.tmPagesArticlesCrumb,
        children: [
          if (async.hasError)
            ErrorState(
              message: errorMessage(async.error!),
              onRetry: () => ref.invalidate(articleProvider(slug)),
            )
          else
            const SkeletonList(itemCount: 2, itemHeight: 280, shrinkWrap: true),
        ],
      );
    }
    final video = a.videoUrl;
    final direct =
        video != null &&
        RegExp(r'\.(mp4|webm)(\?|$)').hasMatch(video.toLowerCase());
    final youtube = video != null && RegExp(r'youtu\.?be').hasMatch(video);
    final (String label, VoidCallback go) = switch (a.category) {
      'guide' => (l.tmPagesBranchServices, () => context.go('/services')),
      'batteries' => (
        l.tmPagesServicesBrowseBatteries,
        () =>
            context.go('/store', extra: const ProductFilters(type: 'battery')),
      ),
      _ => (l.tmPagesShopTires, () => context.go('/store')),
    };
    return TmPage(
      title: l.tmPagesArticlesCrumb,
      children: [
        InfCover(
          label: _cat(l, a.category) ?? l.tmPagesArticlesLabel,
          title: a.title,
          desc: a.excerpt,
          imageUrl: a.cover,
          asset: _cover,
        ),
        InfRead(
          sections: [
            if (video != null)
              direct || youtube
                  ? VideoTile(
                      url: video,
                      poster: a.cover,
                      asset: _cover,
                      label: a.title,
                    )
                  : Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TmLink(
                        label: '▶ ${l.tmPagesArticlesWatch}',
                        fontSize: 16,
                        onTap: () => launchUrl(
                          Uri.parse(video),
                          mode: LaunchMode.externalApplication,
                        ),
                      ),
                    ),
            for (final (h, b) in articleSections(a.body ?? ''))
              InfSection(title: h.isEmpty ? null : h, children: [infP(b)]),
          ],
          footer: [
            ButtonRow([
              TmButton(label: label, onPressed: go),
              TmButton(
                label: l.tmPagesAskTeam,
                style: TmButtonStyle.outline,
                onPressed: () => showWhatsAppHelp(context),
              ),
            ]),
          ],
        ),
      ],
    );
  }
}
