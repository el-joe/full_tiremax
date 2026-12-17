import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/format.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../data/services_repository.dart';
import '../models/service.dart';

/// Services tab: compact list of bookable services (`GET /services`), each
/// with a Book now action that opens the reservation flow with `service_id`
/// pre-selected, plus a single "book appointment" CTA at the end.
class ServicesScreen extends ConsumerWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final servicesAsync = ref.watch(servicesProvider);
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: AppColors.page,
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(servicesProvider.future),
        child: servicesAsync.when(
          loading: () => const Column(
            children: [
              _ServicesHeader(),
              Expanded(child: SkeletonList(itemHeight: 112)),
            ],
          ),
          error: (error, _) => _Scrollable(
            child: ErrorState(
              message: errorMessage(error),
              onRetry: () => ref.invalidate(servicesProvider),
            ),
          ),
          data: (services) => services.isEmpty
              ? _Scrollable(
                  child: EmptyState(
                    icon: Icons.build_outlined,
                    title: l10n.completeVehicleServices,
                  ),
                )
              : ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: AppSpacing.gutter),
                  itemCount: services.length + 2,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (context, i) {
                    if (i == 0) return const _ServicesHeader();
                    if (i == services.length + 1) {
                      // Website services page sections, below the list.
                      return const Column(
                        children: [
                          SizedBox(height: AppSpacing.sm),
                          ModernTechBanner(),
                          SizedBox(height: AppSpacing.xl),
                          ServiceJourneySection(),
                          SizedBox(height: AppSpacing.lg),
                          WhyChooseGridSection(),
                          SizedBox(height: AppSpacing.xl),
                          ServicesFeaturesSection(),
                          SizedBox(height: AppSpacing.lg),
                        ],
                      );
                    }
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.gutter,
                      ),
                      child: _ServiceCard(service: services[i - 1]),
                    );
                  },
                ),
        ),
      ),
    );
  }
}

/// Lets empty/error states stay pull-to-refresh friendly.
class _Scrollable extends StatelessWidget {
  const _Scrollable({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(height: c.maxHeight, child: child),
      ),
    );
  }
}

/// Dark hero: title, subtitle and a "Book now" CTA over a faded photo.
class _ServicesHeader extends StatelessWidget {
  const _ServicesHeader();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final top = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
        child: ColoredBox(
          color: AppColors.chrome,
          child: Stack(
            children: [
              Positioned.fill(
                child: Opacity(
                  opacity: 0.35,
                  child: Image.asset(
                    'assets/images/serviceImage.jpg',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x4D0E0E0E), AppColors.chrome],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  top + AppSpacing.lg,
                  AppSpacing.gutter,
                  AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.navServices,
                      style: AppTextStyles.display.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      l10n.completeVehicleServices,
                      style: AppTextStyles.body.copyWith(
                        color: const Color(0xFFD4D4D8),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: () => context.push('/reservation'),
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          minimumSize: const Size(44, 48),
                          foregroundColor: AppColors.onPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.event_available_rounded),
                        label: Text(l10n.bookServiceNow),
                      ),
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

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.service});

  final Service service;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasImage = service.image_url != null && service.image_url!.isNotEmpty;
    final description = service.description ?? '';
    void book() => context.push('/reservation?service_id=${service.id}');
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      onTap: book,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 104,
              height: 104,
              child: hasImage
                  ? AppNetworkImage(
                      url: service.image_url,
                      width: 104,
                      height: 104,
                    )
                  : Image.asset(
                      'assets/images/serviceImage.jpg',
                      fit: BoxFit.cover,
                    ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.foregroundLight,
                  ),
                ),
                if (description.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(height: 1.45),
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    if (service.duration_minutes > 0)
                      Flexible(
                        flex: 3,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.gray4,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.schedule,
                                size: 14,
                                color: AppColors.gray2,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Flexible(
                                child: Text(
                                  l10n.durationMinutes(
                                    service.duration_minutes,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.gray2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      flex: 2,
                      child: Text(
                        service.price > 0
                            ? formatIqd(service.price)
                            : l10n.free,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: service.price > 0
                              ? AppColors.foregroundLight
                              : AppColors.green,
                        ),
                      ),
                    ),
                    Semantics(
                      button: true,
                      label: l10n.bookNow,
                      child: InkResponse(
                        onTap: book,
                        radius: 22,
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                            color: AppColors.onPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
