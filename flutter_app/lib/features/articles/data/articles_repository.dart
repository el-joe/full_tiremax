import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';

/// Mirrors the web `Article` type (`GET articles`, `GET articles/{slug}`).
class Article {
  const Article({
    required this.id,
    required this.slug,
    required this.title,
    this.excerpt,
    this.cover,
    this.videoUrl,
    this.body,
    this.publishedAt,
    this.category,
  });

  final int id;
  final String slug;
  final String title;
  final String? excerpt;
  final String? cover;
  final String? videoUrl;

  /// Plain text (web renders it pre-line, never as HTML).
  final String? body;
  final DateTime? publishedAt;

  /// `tires` | `batteries` | `guide` (null for anything else).
  final String? category;

  factory Article.fromJson(Map<String, dynamic> json) {
    String? s(String k) {
      final v = json[k];
      return v is String && v.trim().isNotEmpty ? v.trim() : null;
    }

    return Article(
      id: (json['id'] as num).toInt(),
      slug: json['slug'].toString(),
      title: json['title']?.toString() ?? '',
      excerpt: s('excerpt'),
      cover: s('cover'),
      videoUrl: s('video_url'),
      body: s('body'),
      publishedAt: DateTime.tryParse(json['published_at']?.toString() ?? ''),
      category: const ['tires', 'batteries', 'guide'].contains(json['category'])
          ? json['category'] as String
          : null,
    );
  }
}

class ArticlesRepository {
  ArticlesRepository(this._dio);

  final Dio _dio;

  Future<List<Article>> fetchArticles({int limit = 12}) async {
    final res = await _dio.get('articles', queryParameters: {'limit': limit});
    final data = (res.data as Map<String, dynamic>)['data'] as List<dynamic>;
    return data
        .map((e) => Article.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Article> fetchArticle(String slug) async {
    final res = await _dio.get('articles/${Uri.encodeComponent(slug)}');
    return Article.fromJson(
      (res.data as Map<String, dynamic>)['data'] as Map<String, dynamic>,
    );
  }
}

final articlesRepositoryProvider = Provider<ArticlesRepository>(
  (ref) => ArticlesRepository(ref.watch(apiClientProvider)),
);

/// Latest articles; the home section shows the first 3.
final articlesProvider = FutureProvider<List<Article>>(
  (ref) => ref.watch(articlesRepositoryProvider).fetchArticles(limit: 50),
);

final articleProvider = FutureProvider.family<Article, String>(
  (ref, slug) => ref.watch(articlesRepositoryProvider).fetchArticle(slug),
);
