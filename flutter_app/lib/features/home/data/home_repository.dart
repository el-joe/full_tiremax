import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../models/home_res.dart';

class HomeRepository {
  HomeRepository(this._dio);

  final Dio _dio;

  Future<HomeRes> fetchHome() async {
    final response = await _dio.get('home');
    final body = response.data as Map<String, dynamic>;
    return HomeRes.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<SiteReviews> fetchSiteReviews() async {
    final body = (await _dio.get('site-reviews')).data as Map<String, dynamic>;
    return SiteReviews.fromJson(body['data'] as Map<String, dynamic>);
  }
}

/// `GET site-reviews`: approved 4★+ testimonials plus the store-wide average.
class SiteReviews {
  const SiteReviews({this.average = 0, this.count = 0, this.items = const []});

  final num average;
  final int count;
  final List<({int id, int rating, String comment, String? name})> items;

  factory SiteReviews.fromJson(Map<String, dynamic> json) => SiteReviews(
    average: json['average'] as num? ?? 0,
    count: (json['count'] as num?)?.toInt() ?? 0,
    items: [
      for (final e in (json['items'] as List<dynamic>? ?? const []))
        (
          id: ((e as Map)['id'] as num).toInt(),
          rating: ((e['rating'] as num?)?.toInt() ?? 5).clamp(0, 5),
          comment: e['comment']?.toString() ?? '',
          name: e['name'] as String?,
        ),
    ],
  );
}

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return HomeRepository(ref.watch(apiClientProvider));
});

final siteReviewsProvider = FutureProvider<SiteReviews>(
  (ref) => ref.watch(homeRepositoryProvider).fetchSiteReviews(),
);
