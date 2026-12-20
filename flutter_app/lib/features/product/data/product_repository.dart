import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/paginated_response.dart';
import '../models/product.dart';
import '../models/review.dart';
import '../models/tm_review.dart';

class ProductRepository {
  ProductRepository(this._dio);

  final Dio _dio;

  Future<Product> fetchProduct(int id) async =>
      Product.fromJson(await fetchProductJson(id));

  /// Raw `products/{id}` payload: carries fields the generated [Product]
  /// does not have (`video`).
  Future<Map<String, dynamic>> fetchProductJson(int id) async {
    final response = await _dio.get('products/$id');
    final body = response.data as Map<String, dynamic>;
    return body['data'] as Map<String, dynamic>;
  }

  /// Customer experiences of one [kind] (`text|chat|photo|video`, null = all).
  Future<List<TmReview>> fetchExperiences(int id, {String? kind}) async {
    final response = await _dio.get(
      'reviews/$id',
      queryParameters: {'kind': ?kind},
    );
    final data =
        (response.data as Map<String, dynamic>)['data'] as List<dynamic>;
    return [for (final e in data) TmReview.fromJson(e as Map<String, dynamic>)];
  }

  /// A delivered order of the customer that contains [productId] and is not
  /// reviewed yet (the API accepts a review only from such an order).
  // shortcut: first page of the customer's orders only, page through when customers have 15+ orders
  Future<int?> findReviewableOrder(int productId) async {
    final response = await _dio.get('orders');
    final data = (response.data as Map<String, dynamic>)['data'] as List? ?? [];
    for (final o in data.cast<Map<String, dynamic>>()) {
      if (!const ['delivered', 'completed'].contains(o['status'])) continue;
      final items = (o['items'] as List? ?? []).cast<Map<String, dynamic>>();
      if (items.any(
        (i) => i['product_id'] == productId && i['reviewed'] != true,
      )) {
        return (o['id'] as num).toInt();
      }
    }
    return null;
  }

  /// `POST reviews/{id}` as multipart, with an optional photo / video.
  Future<void> submitExperience(
    int id, {
    required int orderId,
    required int rating,
    required String kind,
    String comment = '',
    String? mediaPath,
  }) async {
    await _dio.post(
      'reviews/$id',
      data: FormData.fromMap({
        'order_id': orderId,
        'rating': rating,
        'kind': kind,
        if (comment.isNotEmpty) 'comment': comment,
        if (mediaPath != null) 'media': await MultipartFile.fromFile(mediaPath),
      }),
    );
  }

  Future<List<Product>> fetchRelated(int id) async {
    final response = await _dio.get('products/$id/related');
    final data =
        (response.data as Map<String, dynamic>)['data'] as List<dynamic>;
    return data
        .map((e) => Product.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<(List<Review>, ProductReviewMeta)> fetchReviews(
    int id, {
    int page = 1,
  }) async {
    final response = await _dio.get(
      'reviews/$id',
      queryParameters: {'page': page},
    );
    final body = response.data as Map<String, dynamic>;
    final data = body['data'] as List<dynamic>;
    final reviews = data
        .map((e) => Review.fromJson(e as Map<String, dynamic>))
        .toList();
    return (reviews, ProductReviewMeta.fromJson(body));
  }

  Future<void> submitReview(
    int id, {
    required num rating,
    required String comment,
  }) async {
    await _dio.post(
      'reviews/$id',
      data: {'rating': rating, 'comment': comment},
    );
  }

  Future<void> addToCart({
    required int productId,
    required int quantity,
  }) async {
    await _dio.post(
      'cart/items',
      data: {'product_id': productId, 'quantity': quantity},
    );
  }
}

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepository(ref.watch(apiClientProvider));
});

final _productJsonProvider = FutureProvider.family<Map<String, dynamic>, int>(
  (ref, id) => ref.watch(productRepositoryProvider).fetchProductJson(id),
);

final productDetailProvider = FutureProvider.family<Product, int>(
  (ref, id) async =>
      Product.fromJson(await ref.watch(_productJsonProvider(id).future)),
);

/// The product's video (`video: {url, poster}`), or null.
final productVideoProvider = FutureProvider.family<ProductVideo?, int>((
  ref,
  id,
) async {
  final v = (await ref.watch(_productJsonProvider(id).future))['video'];
  return v is Map && v['url'] is String
      ? ProductVideo(v['url'] as String, v['poster'] as String?)
      : null;
});

/// Customer experiences of a product, by tab (`all|text|chat|photo|video`).
final productExperiencesProvider =
    FutureProvider.family<List<TmReview>, (int, String)>(
      (ref, key) => ref
          .watch(productRepositoryProvider)
          .fetchExperiences(key.$1, kind: key.$2 == 'all' ? null : key.$2),
    );

final relatedProductsProvider = FutureProvider.family<List<Product>, int>((
  ref,
  id,
) {
  return ref.watch(productRepositoryProvider).fetchRelated(id);
});

class ReviewsState {
  const ReviewsState({
    required this.reviews,
    required this.ratingAvg,
    required this.ratingCount,
  });

  final List<Review> reviews;
  final double ratingAvg;
  final int ratingCount;
}

final productReviewsProvider = FutureProvider.family<ReviewsState, int>((
  ref,
  id,
) async {
  final repository = ref.watch(productRepositoryProvider);
  final (reviews, meta) = await repository.fetchReviews(id);
  return ReviewsState(
    reviews: reviews,
    ratingAvg: meta.ratingAvg,
    ratingCount: meta.ratingCount,
  );
});
