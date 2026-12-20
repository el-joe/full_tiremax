import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/device_state.dart';
import '../../core/theme/app_colors.dart';
import '../../features/store/data/store_repository.dart';
import '../../l10n/l10n.dart';
import '../widgets/tm_widgets.dart';
import '../widgets/web_dropdown.dart';

/// Store filters for a tyre size string such as `205/55 R16` (web
/// `storeHrefForSize`); empty filters when the text is not a size.
ProductFilters filtersForSize(String size) {
  final n = RegExp(r'\d+(\.\d+)?')
      .allMatches(size)
      .map((m) => num.parse(m.group(0)!))
      .toList();
  return n.length < 3
      ? const ProductFilters()
      : ProductFilters(width: n[0], aspectRatio: n[1], rimDiameter: n[2]);
}

/// Opens the store filtered by [size].
void goToStoreForSize(BuildContext context, String size) =>
    GoRouter.of(context).go('/store', extra: filtersForSize(size));

String _trim(num n) => n == n.roundToDouble() ? '${n.round()}' : '$n';

/// Every tyre size of the catalogue as `205/55 R16` (`GET fitments/sizes`).
final tyreSizesProvider = FutureProvider<List<String>>((ref) async {
  final sizes = await ref.watch(storeRepositoryProvider).fetchTyreSizes();
  return {
    for (final s in sizes)
      '${_trim(s.width)}/${_trim(s.aspect_ratio)} R${_trim(s.rim_diameter)}',
  }.toList();
});

/// "By vehicle" form of the web finder: make, model, year and the size the
/// customer confirms (never preselected from the model), then "save and
/// search". Saves [myCarProvider] and calls [onSaved]; without it, opens the
/// store filtered by the confirmed size.
class TmVehicleForm extends ConsumerStatefulWidget {
  const TmVehicleForm({super.key, this.onSaved});

  final ValueChanged<TmCar>? onSaved;

  @override
  ConsumerState<TmVehicleForm> createState() => _TmVehicleFormState();
}

class _TmVehicleFormState extends ConsumerState<TmVehicleForm> {
  int? _make;
  int? _model;
  String? _year;
  String? _size;
  bool _touched = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final car = _touched ? null : ref.watch(myCarProvider);
    final makes = ref.watch(vehicleMakesProvider);
    // the saved car preselects each list once it has loaded (web Finder)
    final makeId =
        _make ?? makes.value?.where((m) => m.name == car?.make).firstOrNull?.id;
    final models = makeId == null
        ? null
        : ref.watch(vehicleModelsProvider(makeId));
    final modelId =
        _model ??
        models?.value?.where((m) => m.name == car?.model).firstOrNull?.id;
    final yearsAsync = modelId == null
        ? null
        : ref.watch(vehicleYearsProvider(modelId));
    // a model without year data still lets the customer save the car
    final years = [
      for (final y
          in (yearsAsync?.value?.isNotEmpty ?? false)
              ? yearsAsync!.value!
              : [for (var i = 0; i <= 26; i++) DateTime.now().year - i])
        '$y',
    ];
    final sizes = ref.watch(tyreSizesProvider);
    final year = _year ?? (years.contains(car?.year) ? car!.year : null);
    final size =
        _size ??
        ((sizes.value ?? const []).contains(car?.size) ? car!.size : null);

    List<DropdownMenuItem<T>> items<T>(Iterable<(T, String)> list) => [
      for (final (v, label) in list)
        DropdownMenuItem(value: v, child: Text(label)),
    ];
    void change(VoidCallback fn) => setState(() {
      // freeze what the saved car preselected before the first edit
      if (!_touched) {
        _make = makeId;
        _model = modelId;
        _year = year;
        _size = size;
        _touched = true;
      }
      fn();
    });

    final ready =
        makeId != null && modelId != null && year != null && size != null;
    Widget pair(Widget a, Widget b) => Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: a),
        const SizedBox(width: 8),
        Expanded(child: b),
      ],
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        pair(
          WebDropdown<int>(
            label: l.tmFinderMake,
            placeholder: l.tmFinderChoose,
            isLoading: makes.isLoading,
            items: items([for (final m in makes.value ?? []) (m.id, m.name)]),
            value: makeId,
            onChanged: (v) => change(() {
              _make = v;
              _model = null;
              _year = null;
            }),
          ),
          WebDropdown<int>(
            label: l.tmFinderModel,
            placeholder: l.tmFinderChoose,
            isLoading: models?.isLoading ?? false,
            items: items([for (final m in models?.value ?? []) (m.id, m.name)]),
            value: modelId,
            onChanged: (v) => change(() {
              _model = v;
              _year = null;
            }),
          ),
        ),
        const SizedBox(height: 8),
        pair(
          WebDropdown<String>(
            label: l.tmFinderYear,
            placeholder: l.tmFinderChoose,
            isLoading: yearsAsync?.isLoading ?? false,
            items: items([
              if (modelId != null)
                for (final y in years) (y, y),
            ]),
            value: year,
            onChanged: (v) => change(() => _year = v),
          ),
          WebDropdown<String>(
            label: l.tmFinderConfirmed,
            placeholder: l.tmFinderChoose,
            isLoading: sizes.isLoading,
            items: [
              for (final s in sizes.value ?? const <String>[])
                DropdownMenuItem(value: s, child: LtrText(s)),
            ],
            value: size,
            onChanged: (v) => change(() => _size = v),
          ),
        ),
        const SizedBox(height: 12),
        TmButton(
          label: l.tmFinderSave,
          onPressed: !ready
              ? null
              : () {
                  final saved = TmCar(
                    make: makes.value!.firstWhere((m) => m.id == makeId).name,
                    model: models!.value!
                        .firstWhere((m) => m.id == modelId)
                        .name,
                    year: year,
                    size: size,
                  );
                  ref.read(myCarProvider.notifier).set(saved);
                  widget.onSaved != null
                      ? widget.onSaved!(saved)
                      : goToStoreForSize(context, saved.size);
                },
        ),
        const SizedBox(height: 12),
        Text(
          l.tmFinderNote,
          style: const TextStyle(fontSize: 14, color: AppColors.muted),
        ),
      ],
    );
  }
}

/// "سيارتي" sheet (web car dialog): the saved car with show tyres / edit /
/// delete, or the vehicle form when no car is saved yet.
Future<void> showMyCarSheet(BuildContext context) => showTmSheet<void>(
  context,
  title: context.l10n.tmShellMyCar,
  child: const _MyCarBody(),
);

class _MyCarBody extends ConsumerStatefulWidget {
  const _MyCarBody();

  @override
  ConsumerState<_MyCarBody> createState() => _MyCarBodyState();
}

class _MyCarBodyState extends ConsumerState<_MyCarBody> {
  bool _editing = false;

  void _showTyres(String size) {
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.go('/store', extra: filtersForSize(size));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final car = ref.watch(myCarProvider);
    if (car == null || _editing) {
      return TmVehicleForm(onSaved: (c) => _showTyres(c.size));
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          car.label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        LtrText(car.size, style: const TextStyle(fontSize: 16)),
        const SizedBox(height: 20),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 7,
          runSpacing: 7,
          children: [
            TmButton(
              label: l.tmCarShow,
              expand: false,
              onPressed: () => _showTyres(car.size),
            ),
            TmButton(
              label: l.tmCarEdit,
              expand: false,
              style: TmButtonStyle.outline,
              onPressed: () => setState(() => _editing = true),
            ),
            TextButton(
              onPressed: () {
                final messenger = ScaffoldMessenger.of(context);
                ref.read(myCarProvider.notifier).set(null);
                Navigator.of(context).pop();
                messenger.showSnackBar(SnackBar(content: Text(l.tmCarDeleted)));
              },
              child: Text(l.tmCarDelete),
            ),
          ],
        ),
      ],
    );
  }
}
