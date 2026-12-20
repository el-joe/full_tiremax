/// `video: {url, poster}` of `products/{id}`.
class ProductVideo {
  const ProductVideo(this.url, this.poster);
  final String url;
  final String? poster;
}

/// A customer experience (`ReviewResource`): hand-written because admin-made
/// ones have no customer, which the generated `Review` requires.
class TmReview {
  const TmReview({
    required this.id,
    required this.rating,
    this.comment = '',
    this.kind = 'text',
    this.mediaUrl,
    this.posterUrl,
    this.name = '',
  });

  factory TmReview.fromJson(Map<String, dynamic> j) {
    final media = j['media_url'] as String?;
    final kind = j['kind'] as String? ?? 'text';
    final customer = j['customer'];
    return TmReview(
      id: (j['id'] as num).toInt(),
      rating: ((j['rating'] as num?) ?? 0).round().clamp(0, 5),
      comment: (j['comment'] as String? ?? '').trim(),
      // a media kind without its file is shown as a written review (web `kindOf`)
      kind: kind != 'text' && (media ?? '').isNotEmpty ? kind : 'text',
      mediaUrl: media,
      posterUrl: j['poster_url'] as String?,
      name:
          ((customer is Map ? customer['name'] : null) ??
                  j['author_name'] ??
                  '')
              .toString()
              .trim(),
    );
  }

  final int id;
  final int rating;
  final String comment;
  final String kind;
  final String? mediaUrl;
  final String? posterUrl;
  final String name;
}
