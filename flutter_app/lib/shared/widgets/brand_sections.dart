import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../features/settings/data/public_settings_repository.dart';
import '../../l10n/l10n.dart';
import 'app_inputs.dart';

/// Website marketing sections rebuilt for mobile (Figma "26 Home — full" and
/// "27 Services — full"). Each is a self-contained block with its own gutter.

const _gutter = EdgeInsets.symmetric(horizontal: AppSpacing.gutter);

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key});
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: Text(title, style: AppTextStyles.title.copyWith(fontSize: 18)),
  );
}

/// Web `BannersGridSection`: four image tiles.
class ServicesGridSection extends ConsumerWidget {
  const ServicesGridSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final img = ref.watch(publicSettingsProvider).value?.images ?? const {};
    final tiles = [
      (
        'tireInstallationBg.jpg',
        l.tireInstallation,
        '/services',
        img['service_image_tire'],
      ),
      (
        'battaryInstallationBg.jpg',
        l.batteryInstallation,
        '/services',
        img['service_image_battery'],
      ),
      (
        'maintenanceServicesBg.jpg',
        l.maintenanceServices,
        '/services',
        img['service_image_maintenance'],
      ),
      (
        'bookAtTheCenterBg.jpg',
        l.bookAtTheCenter,
        '/reservation',
        img['service_image_booking'],
      ),
    ];
    return Padding(
      padding: _gutter,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(l.allInOneSolutionsForYourVehicle),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.15,
            children: [
              for (final t in tiles)
                _ImageTile(
                  asset: 'assets/images/${t.$1}',
                  url: t.$4,
                  title: t.$2,
                  caption: l.explore,
                  onTap: () => context.push(t.$3),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ImageTile extends StatelessWidget {
  const _ImageTile({
    required this.asset,
    this.url,
    required this.title,
    this.caption,
    this.body,
    this.onTap,
    this.titleColor = Colors.white,
  });

  final String asset;

  /// Admin-uploaded image (Settings → Home); [asset] is the fallback.
  final String? url;
  final String title;
  final String? caption;
  final String? body;
  final VoidCallback? onTap;
  final Color titleColor;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Material(
        color: AppColors.chrome,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (url == null)
                Image.asset(asset, fit: BoxFit.cover)
              else
                CachedNetworkImage(
                  imageUrl: url!,
                  fit: BoxFit.cover,
                  placeholder: (_, _) => Image.asset(asset, fit: BoxFit.cover),
                  errorWidget: (_, _, _) =>
                      Image.asset(asset, fit: BoxFit.cover),
                ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x0D0E0E0E), Color(0xF00E0E0E)],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      style: AppTextStyles.bodyStrong.copyWith(
                        color: titleColor,
                      ),
                    ),
                    if (body != null)
                      Text(
                        body!,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    if (caption != null)
                      Row(
                        children: [
                          Text(
                            caption!,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.arrow_forward,
                            size: 12,
                            color: AppColors.primary,
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Web home `ReservationSection`.
class ReservationCtaSection extends StatelessWidget {
  const ReservationCtaSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final points = [
      l.quickAndEasyBooking,
      l.chooseAppointmentAndBranch,
      l.smartBookingSystemWithoutConflicts,
      l.professionalMaintenanceBySpecializedTeam,
    ];
    return Padding(
      padding: _gutter,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.chrome,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.bookYourCarServiceNow,
              style: AppTextStyles.title.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 6),
            Text(
              l.bookServiceDescription,
              style: AppTextStyles.body.copyWith(color: AppColors.gray2),
            ),
            const SizedBox(height: AppSpacing.md),
            for (final p in points)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 11,
                      backgroundColor: AppColors.primary,
                      child: Icon(
                        Icons.check,
                        size: 13,
                        color: AppColors.chrome,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        p,
                        style: AppTextStyles.bodyStrong.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
            PrimaryButton(
              label: l.bookServiceNow,
              onPressed: () => context.push('/reservation'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Web home `WhyUsSection` (cards) + testimonials.
class WhyUsSection extends ConsumerWidget {
  const WhyUsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final img = ref.watch(publicSettingsProvider).value?.images ?? const {};
    final cards = [
      (
        'whyUsBg1.png',
        l.genuineWarranty,
        l.genuineWarrantyDescription,
        img['why_us_image_1'],
      ),
      (
        'whyUsBg2.jpg',
        l.routineMaintenance,
        l.genuineWarrantyDescription,
        img['why_us_image_2'],
      ),
      (
        'whyUsBg3.jpg',
        l.quickTurnaround,
        l.fastServiceDescription,
        img['why_us_image_3'],
      ),
    ];
    final reviews = [
      (l.testimonialName1, l.testimonialCity1, l.testimonial1),
      (l.testimonialName2, l.testimonialCity2, l.testimonial2),
      (l.testimonialName3, l.testimonialCity3, l.testimonial3),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(padding: _gutter, child: SectionTitle(l.whyChooseTireMax)),
        SizedBox(
          height: 220,
          child: ListView.separated(
            padding: _gutter,
            scrollDirection: Axis.horizontal,
            itemCount: cards.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (_, i) => SizedBox(
              width: 220,
              child: _ImageTile(
                asset: 'assets/images/${cards[i].$1}',
                url: cards[i].$4,
                title: cards[i].$2,
                body: cards[i].$3,
                titleColor: AppColors.primary,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Padding(
          padding: _gutter,
          child: Row(
            children: [
              Expanded(child: SectionTitle(l.whatOurCustomersSay)),
              for (var i = 0; i < 5; i++)
                const Padding(
                  padding: EdgeInsets.only(bottom: AppSpacing.md),
                  child: Icon(
                    Icons.star_rounded,
                    size: 18,
                    color: AppColors.primary,
                  ),
                ),
            ],
          ),
        ),
        SizedBox(
          height: 170,
          child: ListView.separated(
            padding: _gutter,
            scrollDirection: Axis.horizontal,
            itemCount: reviews.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (_, i) => Container(
              width: 270,
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.gray),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      '“${reviews[i].$3}”',
                      overflow: TextOverflow.fade,
                      style: AppTextStyles.body,
                    ),
                  ),
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 18,
                        backgroundImage: AssetImage(
                          'assets/images/testimonialUserAvatar.jpg',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              reviews[i].$1,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.label,
                            ),
                            Text(
                              reviews[i].$2,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Web `ContactUsSection`: phone / email / head office from public settings.
class ContactInfoSection extends ConsumerWidget {
  const ContactInfoSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final s = ref.watch(publicSettingsProvider).value ?? const PublicSettings();
    final rows = [
      (
        Icons.phone_outlined,
        l.customerServiceNumber,
        s.sitePhone,
        'tel:${s.sitePhone}',
      ),
      (Icons.mail_outline, l.email, s.siteEmail, 'mailto:${s.siteEmail}'),
      (
        Icons.location_on_outlined,
        l.headOffice,
        s.address.isEmpty ? l.footerAddress : s.address,
        null,
      ),
    ].where((r) => r.$3.isNotEmpty);
    return Padding(
      padding: _gutter,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.contactUs,
              style: AppTextStyles.title.copyWith(fontSize: 18),
            ),
            const SizedBox(height: 6),
            Text(
              l.contactUsDescription,
              style: AppTextStyles.body.copyWith(color: AppColors.gray2),
            ),
            const SizedBox(height: AppSpacing.md),
            for (final r in rows)
              InkWell(
                onTap: r.$4 == null ? null : () => launchUrl(Uri.parse(r.$4!)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: AppColors.primarySubtle,
                        child: Icon(r.$1, size: 18, color: AppColors.onPrimary),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.$2, style: AppTextStyles.caption),
                            Text(
                              r.$3,
                              style: AppTextStyles.bodyStrong,
                              textDirection: r.$4 == null
                                  ? null
                                  : TextDirection.ltr,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
            SecondaryButton(
              label: l.contactUs,
              onPressed: () => context.push('/contact'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Web services `ServicesList` banner: "Modern technology".
class ModernTechBanner extends StatelessWidget {
  const ModernTechBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: _gutter,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.chrome,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 22,
              backgroundColor: AppColors.primary,
              child: Icon(Icons.memory, color: AppColors.chrome),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.modernTechnology,
                    style: AppTextStyles.bodyStrong.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  Text(
                    l.modernTechnologyDescription,
                    style: AppTextStyles.caption.copyWith(color: Colors.white),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Web services `ServiceSteps`: 4-step vertical timeline.
class ServiceJourneySection extends StatelessWidget {
  const ServiceJourneySection({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final steps = [
      (
        Icons.build_outlined,
        l.journeyChooseService,
        l.journeyChooseServiceDesc,
      ),
      (Icons.calendar_month_outlined, l.journeySchedule, l.journeyScheduleDesc),
      (Icons.location_on_outlined, l.journeyVisit, l.journeyVisitDesc),
      (Icons.directions_car_outlined, l.journeyPickUp, l.journeyPickUpDesc),
    ];
    return Padding(
      padding: _gutter,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(l.serviceJourneyTitle),
          for (var i = 0; i < steps.length; i++)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: AppColors.primary,
                        child: Icon(
                          steps[i].$1,
                          size: 20,
                          color: AppColors.chrome,
                        ),
                      ),
                      if (i < steps.length - 1)
                        Expanded(
                          child: Container(width: 2, color: AppColors.gray),
                        ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(
                        top: 2,
                        bottom: AppSpacing.lg,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${i + 1}. ${steps[i].$2}',
                            style: AppTextStyles.bodyStrong,
                          ),
                          Text(steps[i].$3, style: AppTextStyles.caption),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Web services `WhyChoose`: five benefit cards in a 2-column grid.
class WhyChooseGridSection extends StatelessWidget {
  const WhyChooseGridSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final items = [
      (
        Icons.verified_outlined,
        l.certifiedExperts,
        l.certifiedExpertsDescription,
      ),
      (
        Icons.shield_outlined,
        l.advancedEquipment,
        l.advancedEquipmentDescription,
      ),
      (Icons.speed, l.fastTurnaround, l.fastTurnaroundDescription),
      (
        Icons.home_repair_service_outlined,
        l.serviceWarranty,
        l.serviceWarrantyDescription,
      ),
      (
        Icons.gps_fixed,
        l.exceptionalPrecision,
        l.exceptionalPrecisionDescription,
      ),
    ];
    return Padding(
      padding: _gutter,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(l.whyChooseTireMax),
          LayoutBuilder(
            builder: (context, c) {
              final w = (c.maxWidth - 10) / 2;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final it in items)
                    Container(
                      width: w,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: AppColors.primarySubtle,
                            child: Icon(
                              it.$1,
                              size: 18,
                              color: AppColors.onPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(it.$2, style: AppTextStyles.label),
                          const SizedBox(height: 2),
                          Text(it.$3, style: AppTextStyles.caption),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Web services `FeaturesSection` + `ReservationBanner`.
class ServicesFeaturesSection extends StatelessWidget {
  const ServicesFeaturesSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget row(IconData i, String t, String d) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.primarySubtle,
            child: Icon(i, size: 18, color: AppColors.onPrimary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t, style: AppTextStyles.bodyStrong),
                Text(d, style: AppTextStyles.caption),
              ],
            ),
          ),
        ],
      ),
    );
    return Padding(
      padding: _gutter,
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: ColoredBox(
              color: AppColors.card,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Image.asset(
                    'assets/images/servicesFeatureSectionImage.png',
                    height: 170,
                    fit: BoxFit.cover,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    child: Column(
                      children: [
                        row(
                          Icons.favorite_border,
                          l.customerSatisfaction,
                          l.customerCareDescription,
                        ),
                        row(
                          Icons.support_agent,
                          l.dedicatedSupport,
                          l.dedicatedSupportDescription,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Opacity(
                    opacity: 0.45,
                    child: Image.asset(
                      'assets/images/servicesReserveBanner.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Container(
                  color: AppColors.chrome.withValues(alpha: 0.75),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l.ctaTitle,
                        style: AppTextStyles.title.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l.ctaDescription,
                        style: AppTextStyles.body.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      PrimaryButton(
                        label: l.bookYourAppointmentNow,
                        onPressed: () => context.push('/reservation'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
