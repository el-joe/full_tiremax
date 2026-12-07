import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';

/// Mirrors `frontend/helpers/getPublicSettings.ts` (`GET /settings/public`).
class PublicSettings {
  const PublicSettings({
    this.whatsappUrl = '',
    this.whatsappButtonEnabled = false,
    this.sitePhone = '',
    this.siteEmail = '',
    this.address = '',
    this.social = const {},
    this.announcementEnabled = false,
    this.announcementText = '',
    this.announcementLink = '',
    this.expertCallUrl = '',
    this.expertWhatsappUrl = '',
    this.googleReviewsUrl = '',
    this.images = const {},
    this.aboutTitle = '',
    this.aboutText = '',
  });

  final String whatsappUrl;
  final bool whatsappButtonEnabled;
  final String sitePhone;
  final String siteEmail;
  final String address;

  /// Social links keyed by network (`facebook`, `instagram`, …); empty ones dropped.
  final Map<String, String> social;

  /// Home promo strip (admin → Settings → Home); messages split on `|` or new lines.
  final bool announcementEnabled;
  final String announcementText;
  final String announcementLink;

  /// "Talk to a tire expert": `tel:` and `wa.me` links built by the backend.
  final String expertCallUrl;
  final String expertWhatsappUrl;
  final String googleReviewsUrl;

  /// Admin-uploaded storefront images keyed by setting name
  /// (`card_banner_1`, `service_image_tire`, `why_us_image_1`, …); empty ones dropped.
  final Map<String, String> images;

  /// About page copy (admin → Settings → Home).
  final String aboutTitle;
  final String aboutText;

  List<String> get announcements => announcementEnabled
      ? announcementText
            .split(RegExp(r'[|\n]'))
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList()
      : const [];

  bool get showExpert =>
      expertCallUrl.isNotEmpty || expertWhatsappUrl.isNotEmpty;

  bool get showWhatsapp => whatsappButtonEnabled && whatsappUrl.isNotEmpty;

  static const imageKeys = [
    'card_banner_1',
    'card_banner_2',
    'service_image_maintenance',
    'service_image_booking',
    'service_image_battery',
    'service_image_tire',
    'why_us_image_1',
    'why_us_image_2',
    'why_us_image_3',
    'about_image',
  ];

  factory PublicSettings.fromJson(Map<String, dynamic> json) {
    final enabled = json['whatsapp_button_enabled'];
    String str(String k) =>
        (json[k] is String) ? (json[k] as String).trim() : '';
    return PublicSettings(
      whatsappUrl: (json['whatsapp_url'] as String?)?.trim() ?? '',
      whatsappButtonEnabled:
          enabled == true ||
          enabled == 1 ||
          enabled == '1' ||
          enabled == 'true',
      sitePhone: (json['site_phone'] as String?)?.trim() ?? '',
      siteEmail: (json['site_email'] as String?)?.trim() ?? '',
      address: (json['address'] as String?)?.trim() ?? '',
      social: {
        if (json['social'] is Map)
          for (final e in (json['social'] as Map).entries)
            if (e.value is String && (e.value as String).trim().isNotEmpty)
              '${e.key}': (e.value as String).trim(),
      },
      announcementEnabled: json['announcement_enabled'] == true,
      announcementText: str('announcement_text'),
      announcementLink: str('announcement_link'),
      expertCallUrl: str('expert_call_url'),
      expertWhatsappUrl: str('expert_whatsapp_url'),
      googleReviewsUrl: str('google_reviews_url'),
      aboutTitle: str('about_title'),
      aboutText: str('about_text'),
      images: {
        for (final k in imageKeys)
          if (str(k).isNotEmpty) k: str(k),
      },
    );
  }
}

final publicSettingsProvider = FutureProvider<PublicSettings>((ref) async {
  try {
    final response = await ref.watch(apiClientProvider).get('settings/public');
    final body = response.data;
    final data =
        body is Map<String, dynamic> && body['data'] is Map<String, dynamic>
        ? body['data'] as Map<String, dynamic>
        : (body is Map<String, dynamic> ? body : <String, dynamic>{});
    return PublicSettings.fromJson(data);
  } on DioException {
    return const PublicSettings();
  }
});
