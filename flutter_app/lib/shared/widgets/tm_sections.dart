import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/device_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../l10n/l10n.dart';
import '../sheets/whatsapp_help_sheet.dart';
import 'shimmer_box.dart';
import 'tm_widgets.dart';

const _ink = TextStyle(color: AppColors.ink);

/// Last products seen on this device (web `Recent`); empty when none.
class TmRecent extends ConsumerWidget {
  const TmRecent({super.key, this.excludeId, this.gutter = AppSpacing.gutter});

  final int? excludeId;

  /// Side padding; 0 inside a page that already has its own gutter.
  final double gutter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref
        .watch(recentlyViewedProvider)
        .where((p) => p.id != excludeId)
        .toList();
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: gutter, vertical: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.tmHomeRecent,
            style: _ink.copyWith(fontSize: 21, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          for (final p in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: AppColors.card,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadii.button),
                  side: const BorderSide(color: Color(0xFFD8D8D8)),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => context.push('/product/${p.id}'),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        AppNetworkImage(
                          url: p.image,
                          width: 60,
                          height: 65,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.name,
                                style: _ink.copyWith(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (p.size.isNotEmpty)
                                LtrText(
                                  p.size,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF596168),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The three buying questions under the home page (web `Faq`).
class TmFaq extends StatefulWidget {
  const TmFaq({super.key, this.gutter = AppSpacing.gutter});

  /// Side margin; 0 inside a page that already has its own gutter.
  final double gutter;

  @override
  State<TmFaq> createState() => _TmFaqState();
}

class _TmFaqState extends State<TmFaq> {
  final _open = <int>{};

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final items = [
      (l.tmHomeFaqQ1, l.tmHomeFaqA1),
      (l.tmHomeFaqQ2, l.tmHomeFaqA2),
      (l.tmHomeFaqQ3, l.tmHomeFaqA3),
    ];
    const answer = TextStyle(fontSize: 16, height: 1.6, color: AppColors.ink);
    return TmPanel(
      margin: EdgeInsets.symmetric(horizontal: widget.gutter),
      padding: const EdgeInsets.all(17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.tmHomeFaqTitle,
            style: _ink.copyWith(fontSize: 21, fontWeight: FontWeight.w700),
          ),
          for (final (i, (q, a)) in items.indexed) ...[
            if (i > 0) const Divider(height: 1, color: Color(0xFFDDDDDD)),
            Semantics(
              button: true,
              expanded: _open.contains(i),
              child: InkWell(
                onTap: () => setState(
                  () => _open.contains(i) ? _open.remove(i) : _open.add(i),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  child: Row(
                    children: [
                      Icon(
                        _open.contains(i)
                            ? Icons.arrow_drop_down
                            : Directionality.of(context) == TextDirection.rtl
                            ? Icons.arrow_left
                            : Icons.arrow_right,
                        size: 22,
                        color: AppColors.ink,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          q,
                          style: _ink.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (_open.contains(i))
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: i == 0
                    ? Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 6,
                        children: [
                          Text(a, style: answer),
                          TmLink(
                            label: l.tmHomeFaqAsk,
                            fontSize: 16,
                            onTap: () => showWhatsAppHelp(context),
                          ),
                        ],
                      )
                    : Text(a, style: answer),
              ),
          ],
        ],
      ),
    );
  }
}
