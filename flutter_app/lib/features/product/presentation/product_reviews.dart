import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/protected_action.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../data/product_repository.dart';
import '../models/product.dart';
import '../models/tm_review.dart';
import 'write_review_sheet.dart';

/// Poster with a play button; the app has no video player package, so the
/// video opens in the system player.
class VideoTile extends StatelessWidget {
  const VideoTile({super.key, required this.url, this.poster, this.label});
  final String url;
  final String? poster;
  final String? label;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: InkWell(
      onTap: () =>
          launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: Color(0xFF111111)),
            if ((poster ?? '').isNotEmpty)
              AppNetworkImage(url: poster, fit: BoxFit.contain),
            const Center(
              child: CircleAvatar(
                radius: 26,
                backgroundColor: Colors.black54,
                child: Icon(Icons.play_arrow, color: Colors.white, size: 34),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// "تجارب الزبائن" (web `Reviews.tsx`): written reviews, chat screenshots,
/// photos and videos, filtered by kind, plus "+ أضف تجربة".
class ProductReviews extends ConsumerStatefulWidget {
  const ProductReviews({super.key, required this.product, required this.size});
  final Product product;
  final String size;

  @override
  ConsumerState<ProductReviews> createState() => _ProductReviewsState();
}

class _ProductReviewsState extends ConsumerState<ProductReviews> {
  String _tab = 'all';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = widget.product;
    final label = widget.size.isEmpty ? p.name : '${p.name} · ${widget.size}';
    final tabs = {
      'all': l.tmProductRvTabsAll,
      'text': l.tmProductRvTabsText,
      'chat': l.tmProductRvTabsChat,
      'photo': l.tmProductRvTabsPhoto,
      'video': l.tmProductRvTabsVideo,
    };
    final rows =
        (ref.watch(productExperiencesProvider((p.id, _tab))).value ?? const [])
            .where((r) => _tab == 'all' || r.kind == _tab)
            .toList();
    return TmPanel(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.tmProductRvTitle,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 15)),
          const SizedBox(height: 10),
          TmButton(
            label: l.tmProductRvAdd,
            style: TmButtonStyle.dark,
            onPressed: () => requireAuth(
              context,
              ref,
              () => showWriteReviewSheet(
                context,
                p.id,
                label: label,
                startKind: _tab == 'all' ? 'text' : _tab,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 4,
            runSpacing: 6,
            children: [
              for (final e in tabs.entries)
                Semantics(
                  button: true,
                  selected: e.key == _tab,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(30),
                    onTap: () => setState(() => _tab = e.key),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 44),
                      padding: const EdgeInsets.symmetric(horizontal: 9),
                      decoration: BoxDecoration(
                        color: e.key == _tab
                            ? AppColors.ink
                            : const Color(0xFFF4F4F3),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Center(
                        widthFactor: 1,
                        child: Text(
                          e.value,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: e.key == _tab ? Colors.white : AppColors.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (rows.isEmpty)
            Text(
              l.tmProductRvEmpty,
              style: const TextStyle(color: AppColors.muted, height: 1.7),
            ),
          for (final r in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _Experience(r),
            ),
        ],
      ),
    );
  }
}

class _Experience extends StatelessWidget {
  const _Experience(this.r);
  final TmReview r;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final name = r.name.isEmpty ? l.tmProductRvCustomer : r.name;
    final video = r.kind == 'video';
    final cap = switch (r.kind) {
      'chat' => l.tmProductRvChatCap,
      'photo' => l.tmProductRvPhotoCap,
      _ => l.tmProductRvVideoCap,
    };
    final label = r.comment.isNotEmpty ? r.comment : '$cap · $name';
    final Widget child;
    if (r.kind == 'text') {
      child = Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 21,
                  backgroundColor: const Color(0xFFFFF0C3),
                  child: Text(
                    name.characters.first,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                Semantics(
                  label: l.tmProductRvStars(r.rating),
                  child: Row(
                    textDirection: TextDirection.ltr,
                    children: [
                      for (var i = 0; i < 5; i++)
                        Icon(
                          i < r.rating
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          size: 18,
                          color: const Color(0xFFA06500),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (r.comment.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  r.comment,
                  style: const TextStyle(fontSize: 17, height: 1.9),
                ),
              ),
          ],
        ),
      );
    } else {
      final caption = Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: video ? FontWeight.w400 : FontWeight.w700,
                  color: video ? Colors.white : AppColors.ink,
                ),
              ),
            ),
            if (!video) Text(l.tmProductRvZoom),
          ],
        ),
      );
      child = video
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                VideoTile(url: r.mediaUrl!, poster: r.posterUrl, label: label),
                caption,
              ],
            )
          : InkWell(
              onTap: () => showTmSheet<void>(
                context,
                title: label,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: AppNetworkImage(
                    url: r.mediaUrl,
                    fit: BoxFit.contain,
                    height: MediaQuery.sizeOf(context).height * .6,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppNetworkImage(url: r.mediaUrl, height: 190),
                  caption,
                ],
              ),
            );
    }
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: video ? const Color(0xFF131313) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: video ? null : Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}
