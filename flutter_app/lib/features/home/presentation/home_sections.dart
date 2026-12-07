import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/models/branch.dart';
import '../../../core/models/brand.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/format.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../../articles/data/articles_repository.dart';
import '../../checkout/data/checkout_repository.dart';
import '../../product/models/product.dart';
import '../../services/data/services_repository.dart';
import '../../settings/data/public_settings_repository.dart';
import '../../store/data/store_repository.dart';
import '../data/home_repository.dart';

// Mobile versions of the web home sections added on 2026-12-06/07
// (frontend/components/pages/home/*). Each hides itself when it has no data,
// like the web.

const _gutter = EdgeInsets.symmetric(horizontal: AppSpacing.gutter);

/// Opens an admin-entered link: web URLs outside the app, paths in-app.
Future<void> openLink(BuildContext context, String link) async {
  final uri = Uri.tryParse(link);
  if (uri == null) return;
  if (uri.hasScheme) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } else if (context.mounted) {
    context.push(link);
  }
}

class _Title extends StatelessWidget {
  const _Title(this.title, {this.onShowAll, this.trailing});

  final String title;
  final VoidCallback? onShowAll;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.xl,
        AppSpacing.gutter,
        AppSpacing.md,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.title.copyWith(fontSize: 18),
            ),
          ),
          ?trailing,
          if (onShowAll != null)
            TextButton(onPressed: onShowAll, child: Text(context.l10n.showAll)),
        ],
      ),
    );
  }
}

// ── Announcement ────────────────────────────────────────────────────────────

/// Web `AnnouncementBar`: yellow promo strip; several messages rotate.
class AnnouncementStrip extends ConsumerStatefulWidget {
  const AnnouncementStrip({super.key});

  @override
  ConsumerState<AnnouncementStrip> createState() => _AnnouncementStripState();
}

class _AnnouncementStripState extends ConsumerState<AnnouncementStrip> {
  Timer? _timer;
  int _i = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (mounted) setState(() => _i++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(publicSettingsProvider).value;
    final items = s?.announcements ?? const <String>[];
    if (s == null || items.isEmpty) return const SizedBox.shrink();
    final text = items[_i % items.length];
    final link = s.announcementLink;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.lg,
        AppSpacing.gutter,
        0,
      ),
      child: Material(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadii.xl),
          onTap: link.isEmpty ? null : () => openLink(context, link),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                const Icon(
                  Icons.auto_awesome,
                  size: 18,
                  color: AppColors.onPrimary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    child: Text(
                      text,
                      key: ValueKey(text),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.label.copyWith(
                        color: AppColors.onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                if (link.isNotEmpty)
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.onPrimary,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Why Tire Max (six points) ───────────────────────────────────────────────

/// Web `WhyTiremaxPoints`.
class WhyTiremaxPointsSection extends StatelessWidget {
  const WhyTiremaxPointsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final points = [
      (Icons.workspace_premium_outlined, l.whyQualityTitle, l.whyQualityText),
      (Icons.sell_outlined, l.whyPricesTitle, l.whyPricesText),
      (Icons.verified_user_outlined, l.whyWarrantyTitle, l.whyWarrantyText),
      (
        Icons.precision_manufacturing_outlined,
        l.whyEquipmentTitle,
        l.whyEquipmentText,
      ),
      (Icons.handyman_outlined, l.whyInstallTitle, l.whyInstallText),
      (Icons.support_agent, l.whyAfterSalesTitle, l.whyAfterSalesText),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Title(l.whyPointsTitle),
        Padding(
          padding: _gutter,
          child: GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppSpacing.md,
            crossAxisSpacing: AppSpacing.md,
            childAspectRatio: 0.95,
            children: [
              for (final p in points)
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(AppRadii.xl),
                    boxShadow: AppShadows.card,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(p.$1, size: 22, color: AppColors.onPrimary),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(p.$2, maxLines: 2, style: AppTextStyles.bodyStrong),
                      const SizedBox(height: 2),
                      Expanded(
                        child: Text(
                          p.$3,
                          overflow: TextOverflow.fade,
                          style: AppTextStyles.caption,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Brands ──────────────────────────────────────────────────────────────────

/// Web `BrandsStrip`: logo tiles; a tap opens the store filtered by brand.
class BrandsStripSection extends StatelessWidget {
  const BrandsStripSection({super.key, required this.brands});

  final List<Brand> brands;

  @override
  Widget build(BuildContext context) {
    if (brands.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Title(context.l10n.brandsTitle),
        SizedBox(
          height: 64,
          child: ListView.separated(
            padding: _gutter,
            scrollDirection: Axis.horizontal,
            itemCount: brands.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              final b = brands[i];
              return Semantics(
                button: true,
                label: b.name,
                child: Material(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => context.go(
                      '/store',
                      extra: ProductFilters(brandId: b.id),
                    ),
                    child: Container(
                      width: 100,
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      alignment: Alignment.center,
                      child: b.logo == null
                          ? Text(
                              b.name,
                              maxLines: 2,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.label,
                            )
                          : AppNetworkImage(url: b.logo, fit: BoxFit.contain),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ── Installments ────────────────────────────────────────────────────────────

/// Down payment and monthly installment for [total] (web `InstallmentCalculator`).
({double down, double monthly}) installmentEstimate(
  num total,
  num downPercent,
  int months,
) {
  final down = total * downPercent / 100;
  return (
    down: down,
    monthly: total > 0 && months > 0 ? (total - down) / months : 0,
  );
}

/// Web `InstallmentBanner` + `InstallmentCalculator`; terms from `payment-gateways`.
class InstallmentBannerSection extends ConsumerStatefulWidget {
  const InstallmentBannerSection({super.key});

  @override
  ConsumerState<InstallmentBannerSection> createState() =>
      _InstallmentBannerSectionState();
}

class _InstallmentBannerSectionState
    extends ConsumerState<InstallmentBannerSection> {
  final _price = TextEditingController();
  int? _months;

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cfg = ref.watch(installmentInfoProvider).value;
    if (cfg == null || !cfg.enabled || cfg.months.isEmpty) {
      return const SizedBox.shrink();
    }
    final l = context.l10n;
    final months = _months ?? (cfg.months.contains(6) ? 6 : cfg.months.first);
    final total = num.tryParse(_price.text.replaceAll(RegExp(r'\D'), '')) ?? 0;
    final est = installmentEstimate(total, cfg.minDownPercent, months);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.xl,
        AppSpacing.gutter,
        0,
      ),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.credit_score_rounded,
                  color: AppColors.onPrimary,
                  size: 28,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l.installTitle,
                    style: AppTextStyles.title.copyWith(
                      color: AppColors.onPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l.installDesc(cfg.months.join(' / ')),
              style: AppTextStyles.body.copyWith(color: AppColors.onPrimary),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.installPrice, style: AppTextStyles.label),
                  const SizedBox(height: 4),
                  TextField(
                    controller: _price,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      hintText: '1000000',
                      suffixText: l.iqdLabel,
                      isDense: true,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(l.installMonths, style: AppTextStyles.label),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final m in cfg.months)
                        AppChip(
                          label: '$m',
                          selected: m == months,
                          onTap: () => setState(() => _months = m),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${l.installDown} (${cfg.minDownPercent}%)',
                          style: AppTextStyles.body,
                        ),
                      ),
                      Text(
                        formatIqd(est.down.round()),
                        style: AppTextStyles.bodyStrong,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.gray4,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            l.installMonthly,
                            style: AppTextStyles.bodyStrong,
                          ),
                        ),
                        Text(
                          formatIqd(est.monthly.round()),
                          style: AppTextStyles.title.copyWith(fontSize: 18),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(l.installNote, style: AppTextStyles.caption),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Hot offers with countdown ───────────────────────────────────────────────

/// `1d 04h 05m 09s` style label (web `Countdown`); days only when > 0.
String formatCountdown(Duration left, AppLocalizations l) {
  final s = left.isNegative ? 0 : left.inSeconds;
  String p(int n) => n.toString().padLeft(2, '0');
  final d = s ~/ 86400;
  return '${d > 0 ? '$d${l.unitDays} ' : ''}'
      '${p(s % 86400 ~/ 3600)}${l.unitHours} '
      '${p(s % 3600 ~/ 60)}${l.unitMinutes} '
      '${p(s % 60)}${l.unitSeconds}';
}

class CountdownPill extends StatefulWidget {
  const CountdownPill({super.key, required this.endsAt});

  final DateTime endsAt;

  @override
  State<CountdownPill> createState() => _CountdownPillState();
}

class _CountdownPillState extends State<CountdownPill> {
  late final Timer _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _t.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.chrome,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.timer_outlined, size: 13, color: AppColors.primary),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              '${l.endsIn} ${formatCountdown(widget.endsAt.difference(DateTime.now()), l)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Web `HotOffersSection`: before/after price, saving and flash-sale countdown.
class HotOffersSection extends StatelessWidget {
  const HotOffersSection({super.key, required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    final items = products
        .where((p) => p.has_discount || p.is_flash_sale)
        .toList();
    if (items.isEmpty) return const SizedBox.shrink();
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Title(
          l.hotOffers,
          onShowAll: () =>
              context.go('/store?filter_products_badge=special_offer'),
        ),
        SizedBox(
          height: 292,
          child: ListView.separated(
            padding: _gutter,
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (_, i) => _HotOfferCard(product: items[i]),
          ),
        ),
      ],
    );
  }
}

class _HotOfferCard extends StatelessWidget {
  const _HotOfferCard({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final before = product.price;
    final after = product.effective_price;
    final pct = before > 0 ? ((before - after) / before * 100).round() : 0;
    final ends = DateTime.tryParse(product.flash_sale?.ends_at ?? '');
    final image = product.images.isNotEmpty
        ? product.images.first.url
        : product.primary_image;
    return SizedBox(
      width: 200,
      child: AppCard(
        padding: const EdgeInsets.all(10),
        onTap: () => context.push('/product/${product.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AppNetworkImage(
                  url: image,
                  height: 130,
                  width: double.infinity,
                  borderRadius: BorderRadius.circular(16),
                ),
                if (pct > 0)
                  PositionedDirectional(
                    top: 8,
                    start: 8,
                    child: StatusPill(
                      label: '-$pct%',
                      color: Colors.white,
                      background: AppColors.error,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.label,
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: PriceText(
                price: after,
                oldPrice: pct > 0 ? before : null,
                fontSize: 15,
              ),
            ),
            if (pct > 0) ...[
              const SizedBox(height: 2),
              Text(
                '${l.saveAmount} ${formatIqd(before - after)} ($pct%)',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.green,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            const Spacer(),
            if (ends != null) CountdownPill(endsAt: ends),
          ],
        ),
      ),
    );
  }
}

// ── Services ────────────────────────────────────────────────────────────────

/// Web `ServicesShowcase`: first six services with a booking button.
class ServicesShowcaseSection extends ConsumerWidget {
  const ServicesShowcaseSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final services = ref.watch(servicesProvider).value ?? const [];
    if (services.isEmpty) return const SizedBox.shrink();
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Title(l.ourServices, onShowAll: () => context.go('/services')),
        SizedBox(
          height: 300,
          child: ListView.separated(
            padding: _gutter,
            scrollDirection: Axis.horizontal,
            itemCount: services.length.clamp(0, 6),
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (context, i) {
              final s = services[i];
              return SizedBox(
                width: 250,
                child: AppCard(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: s.image_url == null
                            ? Image.asset(
                                'assets/images/maintenanceServicesBg.jpg',
                                height: 130,
                                fit: BoxFit.cover,
                              )
                            : AppNetworkImage(url: s.image_url, height: 130),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        s.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodyStrong,
                      ),
                      const SizedBox(height: 2),
                      Expanded(
                        child: Text(
                          s.description ?? '',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption,
                        ),
                      ),
                      PrimaryButton(
                        label: l.bookAppointment,
                        icon: Icons.event_available_outlined,
                        onPressed: () => context.push('/reservation'),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ── Branches ────────────────────────────────────────────────────────────────

/// Web `BranchesSection`: address, phone, hours and a map link per branch.
class BranchesSection extends ConsumerWidget {
  const BranchesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final branches = ref.watch(checkoutBranchesProvider).value ?? const [];
    if (branches.isEmpty) return const SizedBox.shrink();
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Title(l.ourBranches),
        for (final b in branches)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              0,
              AppSpacing.gutter,
              AppSpacing.md,
            ),
            child: AppCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: AppColors.primarySubtle,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.storefront_outlined,
                      color: AppColors.onPrimary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(b.name, style: AppTextStyles.bodyStrong),
                        const SizedBox(height: 2),
                        Text(b.address, style: AppTextStyles.caption),
                        if (_hours(b.schedules) case final h?) ...[
                          const SizedBox(height: 4),
                          Text(
                            '${l.workingHours}: $h',
                            style: AppTextStyles.caption,
                          ),
                        ],
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: [
                            if (b.phone.isNotEmpty)
                              _LinkChip(
                                icon: Icons.call_outlined,
                                label: b.phone,
                                ltr: true,
                                onTap: () => launchUrl(
                                  Uri(scheme: 'tel', path: b.phone),
                                ),
                              ),
                            if (b.latitude != 0 || b.longitude != 0)
                              _LinkChip(
                                icon: Icons.map_outlined,
                                label: l.viewMap,
                                onTap: () => launchUrl(
                                  Uri.parse(
                                    'https://www.google.com/maps?q=${b.latitude},${b.longitude}',
                                  ),
                                  mode: LaunchMode.externalApplication,
                                ),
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
      ],
    );
  }

  static String? _hours(List<Schedule> schedules) {
    for (final s in schedules) {
      if (!s.is_closed && s.opens_at != null) {
        return formatTimeRange(s.opens_at, s.closes_at);
      }
    }
    return null;
  }
}

class _LinkChip extends StatelessWidget {
  const _LinkChip({
    required this.icon,
    required this.label,
    required this.onTap,
    this.ltr = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool ltr;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 16),
      label: Text(label, textDirection: ltr ? TextDirection.ltr : null),
      onPressed: onTap,
      backgroundColor: AppColors.gray4,
      side: BorderSide.none,
      shape: const StadiumBorder(),
    );
  }
}

// ── Reviews ─────────────────────────────────────────────────────────────────

/// Web `ReviewsSection`: real approved reviews + Google reviews link.
class SiteReviewsSection extends ConsumerWidget {
  const SiteReviewsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(siteReviewsProvider).value;
    final google =
        ref.watch(publicSettingsProvider).value?.googleReviewsUrl ?? '';
    if ((d == null || d.items.isEmpty) && google.isEmpty) {
      return const SizedBox.shrink();
    }
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Title(
          l.reviewsTitle,
          trailing: d == null || d.count == 0
              ? null
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      size: 18,
                      color: Color(0xFFFFB400),
                    ),
                    const SizedBox(width: 2),
                    Text(
                      '${d.average} · ${l.reviewsCount(d.count)}',
                      style: AppTextStyles.label,
                    ),
                  ],
                ),
        ),
        if (d != null && d.items.isNotEmpty)
          SizedBox(
            height: 170,
            child: ListView.separated(
              padding: _gutter,
              scrollDirection: Axis.horizontal,
              itemCount: d.items.length.clamp(0, 6),
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (_, i) {
                final r = d.items[i];
                return Container(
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
                      Semantics(
                        label: '${r.rating}/5',
                        child: StarRating(
                          rating: r.rating.toDouble(),
                          size: 16,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          r.comment,
                          overflow: TextOverflow.fade,
                          style: AppTextStyles.body,
                        ),
                      ),
                      if (r.name != null)
                        Text(
                          r.name!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.label,
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        if (google.isNotEmpty)
          Padding(
            padding: _gutter,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => openLink(context, google),
                icon: const Icon(Icons.open_in_new_rounded, size: 16),
                label: Text(l.googleReviews),
              ),
            ),
          ),
      ],
    );
  }
}

// ── Articles ────────────────────────────────────────────────────────────────

/// Fallback cover for articles without one (generated, see FLUTTER_SYNC_PLAN.md).
const articleCoverAsset = 'assets/images/article_cover.webp';

class ArticleCard extends StatelessWidget {
  const ArticleCard({super.key, required this.article});

  final Article article;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AppCard(
      padding: const EdgeInsets.all(10),
      onTap: () =>
          context.push('/articles/${Uri.encodeComponent(article.slug)}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 16 / 10,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  article.cover == null
                      ? Image.asset(articleCoverAsset, fit: BoxFit.cover)
                      : AppNetworkImage(url: article.cover),
                  if (article.videoUrl != null)
                    const Center(
                      child: CircleAvatar(
                        radius: 22,
                        backgroundColor: Color(0xCC000000),
                        child: Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            article.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodyStrong,
          ),
          if (article.excerpt != null) ...[
            const SizedBox(height: 2),
            Text(
              article.excerpt!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption,
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          Text(
            l.readMore,
            style: AppTextStyles.label.copyWith(
              color: AppColors.onPrimary,
              decoration: TextDecoration.underline,
              decorationColor: AppColors.primary,
              decorationThickness: 2,
            ),
          ),
        ],
      ),
    );
  }
}

/// Web `ArticlesSection`: latest three.
class ArticlesSection extends ConsumerWidget {
  const ArticlesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(articlesProvider).value ?? const [];
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Title(
          context.l10n.articlesTitle,
          onShowAll: () => context.push('/articles'),
        ),
        SizedBox(
          // fixed cover + text that grows with the user's font size
          height: 190 + MediaQuery.textScalerOf(context).scale(110),
          child: ListView.separated(
            padding: _gutter,
            scrollDirection: Axis.horizontal,
            itemCount: items.length.clamp(0, 3),
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (_, i) =>
                SizedBox(width: 260, child: ArticleCard(article: items[i])),
          ),
        ),
      ],
    );
  }
}

// ── Expert button ───────────────────────────────────────────────────────────

/// Web `ExpertChatButton`: yellow headset FAB → call or WhatsApp a tire expert.
class ExpertFab extends ConsumerWidget {
  const ExpertFab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(publicSettingsProvider).value;
    if (s == null || !s.showExpert) return const SizedBox.shrink();
    final l = context.l10n;
    return Tooltip(
      message: l.expertTitle,
      child: Material(
        color: AppColors.primary,
        shape: const CircleBorder(),
        elevation: 6,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => _open(context, s),
          child: const Padding(
            padding: EdgeInsets.all(10),
            child: Icon(
              Icons.headset_mic_rounded,
              color: AppColors.onPrimary,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context, PublicSettings s) {
    final l = context.l10n;
    showAppBottomSheet<void>(
      context,
      (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.gutter),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.expertTitle, style: AppTextStyles.title),
              const SizedBox(height: AppSpacing.lg),
              if (s.expertCallUrl.isNotEmpty)
                PrimaryButton(
                  label: l.callNow,
                  icon: Icons.call_rounded,
                  onPressed: () => openLink(ctx, s.expertCallUrl),
                ),
              if (s.expertCallUrl.isNotEmpty && s.expertWhatsappUrl.isNotEmpty)
                const SizedBox(height: AppSpacing.md),
              if (s.expertWhatsappUrl.isNotEmpty)
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF25D366),
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(AppSpacing.buttonHeight),
                  ),
                  onPressed: () => openLink(ctx, s.expertWhatsappUrl),
                  icon: const Icon(Icons.chat_rounded),
                  label: Text(l.whatsappLabel),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
