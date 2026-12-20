import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/branch.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/format.dart';
import '../../../shared/widgets/widgets.dart';
import '../../reservation/data/reservation_repository.dart';

// Building blocks of the web's info pages (`components/tm/pages/Inf.tsx`,
// `bits.tsx`, `.inf*` / `.sv-*` rules) shared by services, about, articles,
// contact, legal, notifications and the account tab.

const tmH1 = TextStyle(
  fontSize: 24,
  height: 1.5,
  fontWeight: FontWeight.w700,
  color: AppColors.ink,
);
const tmH2 = TextStyle(
  fontSize: 20,
  height: 1.55,
  fontWeight: FontWeight.w700,
  color: AppColors.ink,
);
const tmH3 = TextStyle(
  fontSize: 18,
  height: 1.6,
  fontWeight: FontWeight.w700,
  color: AppColors.ink,
);
const tmBody = TextStyle(fontSize: 16, height: 1.9, color: Color(0xFF414141));
const tmMuted = TextStyle(fontSize: 15, height: 1.6, color: Color(0xFF505050));

/// [text] isolated as left-to-right inside an Arabic sentence (web `<bdi dir="ltr">`).
String ltrIso(Object? text) =>
    '${String.fromCharCode(0x2066)}$text${String.fromCharCode(0x2069)}';

/// Localized date/time with Western digits (web `fmtDate`: `-u-nu-latn`).
String tmDate(String pattern, DateTime date) =>
    formatDateLocalized(pattern, date).replaceAllMapped(
      RegExp('[\u0660-\u0669]'),
      (m) => '${m[0]!.codeUnitAt(0) - 0x660}',
    );

/// Main branch from the admin (web `getMainBranch`); null while loading/down.
final mainBranchProvider = Provider<Branch?>((ref) {
  final list = ref.watch(reservationBranchesProvider).value ?? const [];
  if (list.isEmpty) return null;
  return list.firstWhere((b) => b.is_main, orElse: () => list.first);
});

/// "name · address" of a branch.
String branchPlace(Branch b) =>
    [b.name, b.address].where((x) => x.isNotEmpty).join(' · ');

/// `["09:00", "18:00"]` for today in Iraq, or null when closed (web `todayHours`).
(String, String)? todayHours(Branch b, {DateTime? now}) {
  final baghdad = (now ?? DateTime.now()).toUtc().add(const Duration(hours: 3));
  final dow = baghdad.weekday % 7; // API: 0 = Sunday
  for (final s in b.schedules) {
    if (s.day_of_week != dow) continue;
    final open = s.opens_at, close = s.closes_at;
    if (s.is_closed || open == null || close == null) return null;
    if (open.length < 5 || close.length < 5) return null;
    return (open.substring(0, 5), close.substring(0, 5));
  }
  return null;
}

/// A web page inside the native chrome: ink app bar with [title], page
/// background, gutter, and room for the floating WhatsApp button.
class TmPage extends StatelessWidget {
  const TmPage({
    super.key,
    required this.title,
    required this.children,
    this.onRefresh,
    this.gap = 15,
  });

  final String title;
  final List<Widget> children;
  final Future<void> Function()? onRefresh;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final list = ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.gutter,
        AppSpacing.gutter,
        96,
      ),
      itemCount: children.length,
      separatorBuilder: (_, _) => SizedBox(height: gap),
      itemBuilder: (_, i) => children[i],
    );
    return Scaffold(
      backgroundColor: AppColors.page,
      appBar: TmAppBar(title: title),
      body: onRefresh == null
          ? list
          : RefreshIndicator(onRefresh: onRefresh!, child: list),
    );
  }
}

/// Sets the floating WhatsApp button's sentence while the page is open (web
/// `WaLead`).
class WaLead extends ConsumerStatefulWidget {
  const WaLead({super.key, required this.text, required this.child});

  final String text;
  final Widget child;

  @override
  ConsumerState<WaLead> createState() => _WaLeadState();
}

class _WaLeadState extends ConsumerState<WaLead> {
  late final WaLeadNotifier _lead = ref.read(waLeadProvider.notifier);

  @override
  void initState() {
    super.initState();
    final lead = _lead, text = widget.text;
    // providers cannot change while the tree builds
    Future.microtask(() => lead.put(this, text));
  }

  @override
  void dispose() {
    final lead = _lead;
    Future.microtask(() => lead.clear(this));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Green WhatsApp pill that opens the help sheet (web `WaButton`).
class WaButton extends StatelessWidget {
  const WaButton({super.key, required this.label, this.lead});

  final String label;
  final String? lead;

  @override
  Widget build(BuildContext context) => TmButton(
    label: label,
    style: TmButtonStyle.whatsapp,
    expand: false,
    onPressed: () => showWhatsAppHelp(context, lead: lead),
  );
}

/// Two slanted yellow bars + label (web `.eyebrow`).
class Eyebrow extends StatelessWidget {
  const Eyebrow(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    Widget bar() => Transform(
      transform: Matrix4.skewX(-0.35),
      child: Container(width: 5, height: 14, color: AppColors.primary),
    );
    return Row(
      children: [
        bar(),
        const SizedBox(width: 4),
        bar(),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}

/// Admin image, else the bundled [asset].
class InfImage extends StatelessWidget {
  const InfImage({
    super.key,
    required this.url,
    required this.asset,
    required this.height,
    this.radius = 0,
  });

  final String? url;
  final String asset;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    if (url != null && url!.isNotEmpty) {
      return AppNetworkImage(
        url: url,
        height: height,
        width: double.infinity,
        borderRadius: r,
      );
    }
    return ClipRRect(
      borderRadius: r,
      child: Image.asset(
        asset,
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
      ),
    );
  }
}

/// Dark cover of the info pages (web `InfCover`, mobile: image on top).
class InfCover extends StatelessWidget {
  const InfCover({
    super.key,
    required this.label,
    required this.title,
    this.desc,
    this.imageUrl,
    required this.asset,
    this.action,
  });

  final String label;
  final String title;
  final String? desc;
  final String? imageUrl;
  final String asset;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: ColoredBox(
        color: AppColors.ink,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InfImage(url: imageUrl, asset: asset, height: 190),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Eyebrow(label),
                  const SizedBox(height: 16),
                  Text(title, style: tmH1.copyWith(color: Colors.white)),
                  if (desc != null && desc!.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      desc!,
                      style: tmBody.copyWith(color: const Color(0xFFEEEEEE)),
                    ),
                  ],
                  if (action != null) ...[const SizedBox(height: 16), action!],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Reading panel of an article / legal page (web `.inf-read`): sections split
/// by a hairline.
class InfRead extends StatelessWidget {
  const InfRead({super.key, required this.sections, this.footer = const []});

  final List<Widget> sections;
  final List<Widget> footer;

  @override
  Widget build(BuildContext context) {
    return TmPanel(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, s) in sections.indexed) ...[
            if (i > 0)
              const Padding(
                padding: EdgeInsets.only(top: 24, bottom: 20),
                child: Divider(height: 1, color: AppColors.navBorder),
              ),
            s,
          ],
          for (final f in footer) ...[const SizedBox(height: 24), f],
        ],
      ),
    );
  }
}

/// Heading + paragraphs of one reading section.
class InfSection extends StatelessWidget {
  const InfSection({
    super.key,
    this.title,
    this.h1 = false,
    this.children = const [],
  });

  final String? title;
  final bool h1;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (title != null) ...[
        Text(title!, style: h1 ? tmH1 : tmH2),
        const SizedBox(height: 8),
      ],
      ...children,
    ],
  );
}

Widget infP(String text) => Text(text, style: tmBody);

Widget infBullets(List<String> items) => Padding(
  padding: const EdgeInsets.only(top: 8),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final t in items)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsetsDirectional.only(start: 6, end: 10),
              child: Text('•', style: tmBody),
            ),
            Expanded(child: Text(t, style: tmBody)),
          ],
        ),
    ],
  ),
);

/// Two buttons side by side (web `.row` of `.btn`s).
class ButtonRow extends StatelessWidget {
  const ButtonRow(this.children, {super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final (i, c) in children.indexed) ...[
        if (i > 0) const SizedBox(width: 9),
        Expanded(child: c),
      ],
    ],
  );
}

/// Order / booking status pill (web account `Status`): green with a dot, red
/// for cancelled / refunded / failed / no-show.
class TmStatusTag extends StatelessWidget {
  const TmStatusTag(this.status, {super.key});

  final String status;

  @override
  Widget build(BuildContext context) {
    final bad = const [
      'cancelled',
      'canceled',
      'refunded',
      'failed',
      'no_show',
    ].contains(status);
    final color = bad ? const Color(0xFFA12918) : const Color(0xFF09653A);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 3),
      decoration: BoxDecoration(
        color: bad ? const Color(0xFFFDECEA) : const Color(0xFFEDF6EF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              statusLabel(status),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Heading of an account section with an optional action (web `Head`).
class AcHead extends StatelessWidget {
  const AcHead({super.key, required this.title, this.text, this.action});

  final String title;
  final String? text;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(title, style: tmH1),
      if (text != null)
        Text(
          text!,
          style: const TextStyle(fontSize: 15, color: Color(0xFF575757)),
        ),
      if (action != null) ...[const SizedBox(height: 10), action!],
    ],
  );
}

/// Horizontal row of [PillTab]-style filter chips (web `Chips`).
class AcChips extends StatelessWidget {
  const AcChips({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
  });

  final List<(String, String)> items;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final (v, label) in items)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 6),
            child: PillTab(
              label: label,
              selected: v == value,
              onTap: () => onChanged(v),
            ),
          ),
      ],
    ),
  );
}

/// Rounded filter pill (web `.sv-tabs .btn`: dark when chosen, else outline).
class PillTab extends StatelessWidget {
  const PillTab({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: Material(
      color: selected ? AppColors.ink : Colors.white,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? AppColors.ink : AppColors.inputBorder,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : AppColors.ink,
            ),
          ),
        ),
      ),
    ),
  );
}
