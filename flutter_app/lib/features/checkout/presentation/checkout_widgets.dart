import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';

/// Web `.tm-flow small`.
const tmSmall = TextStyle(fontSize: 14, color: Color(0xFF575757), height: 1.6);
const tmOk = Color(0xFF166446);
const tmDanger = Color(0xFFA12918);

/// Web `.tm-drop` / `.tm-pass`: underlined text button.
class FlowLink extends StatelessWidget {
  const FlowLink(
    this.label, {
    super.key,
    this.onTap,
    this.color = tmDanger,
    this.underline = true,
  });
  final bool underline;
  final String label;
  final VoidCallback? onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5),
        child: Center(
          widthFactor: 1,
          child: Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              decoration: underline ? TextDecoration.underline : null,
              decorationColor: color,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Web `.tm-title`: heading with the yellow bar at its start.
class FlowTitle extends StatelessWidget {
  const FlowTitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.only(start: 12),
    decoration: const BoxDecoration(
      border: BorderDirectional(
        start: BorderSide(color: AppColors.primary, width: 5),
      ),
    ),
    child: Text(
      text,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
    ),
  );
}

/// Web `.tm-row`: label at the start, bold value at the end. [sum] = the ink
/// total bar of the summary, [ok] = green discount.
class FlowRow extends StatelessWidget {
  const FlowRow(
    this.label,
    this.value, {
    super.key,
    this.sum = false,
    this.ok = false,
  });
  final String label;
  final String value;
  final bool sum;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: sum ? 18 : 16,
              fontWeight: sum ? FontWeight.w700 : FontWeight.w400,
              color: sum ? Colors.white : AppColors.ink,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: sum ? 20 : 16,
              fontWeight: sum ? FontWeight.w700 : FontWeight.w600,
              color: sum
                  ? AppColors.primary
                  : ok
                  ? tmOk
                  : AppColors.ink,
            ),
          ),
        ),
      ],
    );
    if (!sum) return row;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(10),
      ),
      child: row,
    );
  }
}

/// Web `.tm-item`: one product line of a summary.
class FlowItem extends StatelessWidget {
  const FlowItem({
    super.key,
    required this.image,
    required this.name,
    this.size = '',
    required this.detail,
    required this.total,
    this.action,
  });
  final String? image;
  final String name;
  final String size;
  final String detail;
  final String total;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.only(bottom: 14),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: Color(0xFFE9E9E9))),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FlowImage(image, width: 52, height: 58),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (size.isNotEmpty) LtrText(size, style: tmSmall),
              Text(detail, style: tmSmall),
              const SizedBox(height: 4),
              Text(
                total,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              ?action,
            ],
          ),
        ),
      ],
    ),
  );
}

/// Web `.tm-bank`: the transfer account on a pale yellow block. [rows] are
/// (label, value) pairs; [header] / [footer] wrap them.
class FlowBank extends StatelessWidget {
  const FlowBank({
    super.key,
    required this.rows,
    this.header = const [],
    this.footer = const [],
  });
  final Iterable<(String, String)> rows;
  final List<Widget> header;
  final List<Widget> footer;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF6DE),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...header,
        for (final (label, value) in rows)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(label, style: tmSmall),
                const SizedBox(width: 12),
                Flexible(
                  child: SelectableText(
                    value,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ...footer,
      ],
    ),
  );
}

/// Web `.tm-img`: product/service thumbnail, wheel icon when there is none.
class FlowImage extends StatelessWidget {
  const FlowImage(
    this.url, {
    super.key,
    this.width = 64,
    this.height = 68,
    this.color = const Color(0xFFF6F6F6),
  });
  final String? url;
  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(10),
    ),
    child: (url ?? '').isEmpty
        ? const TmIcon(TmIcons.wheel, size: 34, color: AppColors.muted)
        : AppNetworkImage(
            url: url!,
            width: width - 4,
            height: height - 8,
            fit: BoxFit.contain,
          ),
  );
}

/// The single optional add-on card (web `OfferCard`): offered, or accepted
/// with a way back.
class OfferCard extends StatelessWidget {
  const OfferCard({
    super.key,
    required this.tag,
    required this.title,
    this.sub,
    this.image,
    required this.price,
    this.priceNote,
    this.before,
    this.after,
    this.note,
    this.added = false,
    required this.action,
    required this.onAction,
    this.onRemove,
    this.onPass,
    this.busy = false,
  });

  final String tag;
  final String title;
  final String? sub;
  final String? image;
  final String price;
  final String? priceNote;
  final String? before;
  final String? after;
  final String? note;
  final bool added;
  final String action;
  final VoidCallback onAction;
  final VoidCallback? onRemove;
  final VoidCallback? onPass;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget cost(String label, String value) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: tmSmall),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9E9),
        border: Border.all(color: AppColors.primary, width: 2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (added)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // an icon, not "✓": the brand font has no check glyph
                    const TmIcon(TmIcons.check, size: 18, color: tmOk),
                    const SizedBox(width: 6),
                    Text(
                      l.tmCheckoutOfferAdded,
                      style: const TextStyle(
                        color: tmOk,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    tag,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              if (added && onRemove != null)
                FlowLink(
                  l.tmCheckoutOfferRemove,
                  onTap: busy ? null : onRemove,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FlowImage(image, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: added ? 16 : 19,
                        fontWeight: FontWeight.w700,
                        height: 1.4,
                      ),
                    ),
                    if (!added && sub != null) Text(sub!, style: tmSmall),
                    Text.rich(
                      TextSpan(
                        text: price,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: added ? FontWeight.w400 : FontWeight.w700,
                        ),
                        children: [
                          if (priceNote != null)
                            TextSpan(text: ' $priceNote', style: tmSmall),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (before != null && after != null) ...[
            const Divider(height: 25, color: Color(0xFFDFD4B8)),
            Row(
              children: [
                cost(l.tmCheckoutOfferWithout, before!),
                Container(width: 1, height: 40, color: const Color(0xFFDFD4B8)),
                const SizedBox(width: 12),
                cost(l.tmCheckoutOfferWith, after!),
              ],
            ),
            const Divider(height: 25, color: Color(0xFFDFD4B8)),
          ] else
            const SizedBox(height: 12),
          if (note != null) ...[
            Text(note!, style: tmSmall),
            const SizedBox(height: 8),
          ],
          if (!added)
            TmButton(
              label: action,
              style: TmButtonStyle.dark,
              onPressed: busy ? null : onAction,
            ),
          if (!added && onPass != null)
            Center(
              child: FlowLink(
                l.tmCheckoutOfferPass,
                onTap: onPass,
                color: const Color(0xFF414141),
              ),
            ),
        ],
      ),
    );
  }
}

const _stepNow = {
  'pending': 1,
  'confirmed': 2,
  'processing': 2,
  'shipped': 3,
  'delivered': 4,
  'completed': 4,
};

/// The 4 tracking steps driven by the order / booking status (web `TrackSteps`).
class TrackSteps extends StatelessWidget {
  const TrackSteps({super.key, required this.status, required this.branch});
  final String status;
  final bool branch;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final now = _stepNow[status];
    if (now == null) return Text(statusLabel(status));
    final steps = [
      l.tmTrackStepReceived,
      status == 'pending' ? l.tmTrackStepWaiting : l.tmTrackStepConfirmed,
      l.tmTrackStepPreparing,
      branch ? l.tmTrackStepPickup : l.tmTrackStepDelivery,
    ];
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 16,
                  child: Column(
                    children: [
                      Container(
                        width: 14,
                        height: 14,
                        margin: const EdgeInsets.only(top: 6),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i <= now
                              ? AppColors.primary
                              : const Color(0xFFDDDDDD),
                        ),
                      ),
                      if (i < steps.length - 1)
                        Expanded(
                          child: Container(
                            width: 2,
                            color: i < now
                                ? AppColors.primary
                                : const Color(0xFFDDDDDD),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          steps[i],
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: i == now
                                ? FontWeight.w700
                                : FontWeight.w400,
                            color: i < now
                                ? const Color(0xFF155F43)
                                : i == now
                                ? AppColors.ink
                                : const Color(0xFF555555),
                          ),
                        ),
                        if (i == 1 && status == 'pending')
                          Text(
                            branch
                                ? l.tmTrackStepWaitingBranch
                                : l.tmTrackStepWaitingDelivery,
                            style: tmSmall,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
