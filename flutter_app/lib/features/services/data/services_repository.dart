import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../models/service.dart';

class ServicesRepository {
  ServicesRepository(this._dio);

  final Dio _dio;

  Future<List<Service>> fetchServices() async {
    final response = await _dio.get('services');
    final data =
        (response.data as Map<String, dynamic>)['data'] as List<dynamic>;
    return data
        .map((e) => Service.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// `GET services/{slug}` (web service page).
  Future<ServiceDetail> fetchService(String slug) async {
    final response = await _dio.get('services/${Uri.encodeComponent(slug)}');
    return ServiceDetail.fromJson(
      (response.data as Map<String, dynamic>)['data'] as Map<String, dynamic>,
    );
  }
}

/// A service plus the detail-page fields the freezed [Service] does not have
/// (`long_description`, `video`, `faqs`), read from the raw JSON.
class ServiceDetail {
  const ServiceDetail({
    required this.service,
    this.longDescription,
    this.videoUrl,
    this.videoPoster,
    this.faqs = const [],
  });

  factory ServiceDetail.fromJson(Map<String, dynamic> json) {
    String? s(Object? v) => v is String && v.trim().isNotEmpty ? v : null;
    final video = json['video'];
    return ServiceDetail(
      service: Service.fromJson(json),
      longDescription: s(json['long_description']),
      videoUrl: video is Map ? s(video['url']) : null,
      videoPoster: video is Map ? s(video['poster']) : null,
      faqs: [
        for (final f in json['faqs'] as List<dynamic>? ?? const [])
          if (f is Map)
            (
              question: '${f['question'] ?? ''}',
              answer: '${f['answer'] ?? ''}',
            ),
      ],
    );
  }

  final Service service;
  final String? longDescription;
  final String? videoUrl;
  final String? videoPoster;
  final List<({String question, String answer})> faqs;
}

// shortcut: ServiceResource has no category, so the tabs come from slug/name keywords (as web `lib.ts`); use a real field once the API has one.
// "check" is tested first: a battery test is an inspection, not a battery job.
final _groups = {
  'check': RegExp(r'check|inspect|test|diagnos|فحص'),
  'tires': RegExp(
    r'tire|tyre|wheel|puncture|balanc|align|إطار|اطار|تاير|عجل|بلنص|ميزانية|بنچر',
  ),
  'batteries': RegExp(r'batter|بطاري'),
};

/// Tab order of the web services page.
const serviceGroups = ['tires', 'batteries', 'check'];

/// `tires` | `batteries` | `check` | null.
String? serviceGroupOf(Service s) {
  final text = '${s.slug} ${s.name}'.toLowerCase();
  for (final e in _groups.entries) {
    if (e.value.hasMatch(text)) return e.key;
  }
  return null;
}

/// Bundled photo for a service without an admin image (web `serviceImg`).
String serviceFallbackAsset(Service s) {
  if (RegExp(r'balanc|align|بلنص|ميزانية|موازنة|زوايا')
      .hasMatch('${s.slug} ${s.name}')) {
    return 'assets/images/about_hero.webp';
  }
  return switch (serviceGroupOf(s)) {
    'tires' => 'assets/images/tireInstallationBg.jpg',
    'batteries' => 'assets/images/battaryInstallationBg.jpg',
    'check' => 'assets/images/serviceBanner.png',
    _ => 'assets/images/maintenanceServicesBg.jpg',
  };
}

final servicesRepositoryProvider = Provider<ServicesRepository>((ref) {
  return ServicesRepository(ref.watch(apiClientProvider));
});

final serviceDetailProvider = FutureProvider.autoDispose
    .family<ServiceDetail, String>((ref, slug) {
      return ref.watch(servicesRepositoryProvider).fetchService(slug);
    });

final servicesProvider = FutureProvider<List<Service>>((ref) {
  return ref.watch(servicesRepositoryProvider).fetchServices();
});
