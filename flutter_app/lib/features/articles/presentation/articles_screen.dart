import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../../home/presentation/home_sections.dart';
import '../data/articles_repository.dart';

/// Web `/articles`: grid of article cards.
class ArticlesScreen extends ConsumerWidget {
  const ArticlesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final async = ref.watch(articlesProvider);
    return AppScaffold(
      title: l.articlesTitle,
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            ErrorState(onRetry: () => ref.invalidate(articlesProvider)),
        data: (items) => items.isEmpty
            ? EmptyState(icon: Icons.article_outlined, title: l.noArticles)
            : RefreshIndicator(
                onRefresh: () => ref.refresh(articlesProvider.future),
                child: ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.gutter),
                  itemCount: items.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (_, i) => ArticleCard(article: items[i]),
                ),
              ),
      ),
    );
  }
}

/// Web `/articles/[slug]`: cover, optional video (opened outside the app) and
/// the body as plain text, never HTML.
class ArticleDetailScreen extends ConsumerWidget {
  const ArticleDetailScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final async = ref.watch(articleProvider(slug));
    return AppScaffold(
      title: async.value?.title ?? l.articlesTitle,
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            ErrorState(onRetry: () => ref.invalidate(articleProvider(slug))),
        data: (a) => ListView(
          padding: const EdgeInsets.all(AppSpacing.gutter),
          children: [
            Text(a.title, style: AppTextStyles.display.copyWith(fontSize: 24)),
            if (a.publishedAt != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                MaterialLocalizations.of(context)
                    .formatMediumDate(a.publishedAt!.toLocal()),
                style: AppTextStyles.caption,
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: AspectRatio(
                aspectRatio: 16 / 10,
                child: a.cover == null
                    ? Image.asset(articleCoverAsset, fit: BoxFit.cover)
                    : AppNetworkImage(url: a.cover),
              ),
            ),
            if (a.videoUrl != null) ...[
              const SizedBox(height: AppSpacing.md),
              PrimaryButton(
                label: l.watchVideo,
                icon: Icons.play_circle_outline_rounded,
                onPressed: () => launchUrl(
                  Uri.parse(a.videoUrl!),
                  mode: LaunchMode.externalApplication,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            if (a.excerpt != null) ...[
              Text(
                a.excerpt!,
                style: AppTextStyles.bodyStrong.copyWith(height: 1.7),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            if (a.body != null)
              SelectableText(
                a.body!,
                style: AppTextStyles.body.copyWith(
                  height: 1.9,
                  color: AppColors.foregroundLight,
                ),
              ),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }
}
