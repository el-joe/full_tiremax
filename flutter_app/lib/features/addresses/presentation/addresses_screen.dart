import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/city.dart';
import '../../../core/models/governorate.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../../services/presentation/tm_page_bits.dart';
import '../data/addresses_repository.dart';
import '../models/address.dart';
import '../providers/addresses_provider.dart';

/// Web `/profile/address` (`account/Addresses.tsx`): heading with "+ add",
/// one panel per saved address (yellow top bar + label on the default one),
/// set-default / remove behind a confirmation, and the add form in a sheet.
/// The app also keeps "edit" (the API has it; the web does not show it).
class AddressesScreen extends ConsumerWidget {
  const AddressesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final async = ref.watch(addressesProvider);
    final locale = ref.watch(localeProvider).languageCode;
    final addresses = async.value;

    return TmPage(
      title: l.savedAddresses,
      gap: 14,
      onRefresh: () => ref.read(addressesProvider.notifier).refresh(),
      children: [
        AcHead(
          title: l.savedAddresses,
          text: l.manageAddressesDescription,
          action: TmButton(
            label: '+ ${l.addAddress}',
            onPressed: () => _openAddressForm(context),
          ),
        ),
        if (addresses == null)
          async.hasError
              ? ErrorState(
                  message: _errorMessage(async.error!, context),
                  onRetry: () => ref.read(addressesProvider.notifier).refresh(),
                )
              : const SkeletonList(
                  itemCount: 2,
                  itemHeight: 150,
                  shrinkWrap: true,
                )
        else if (addresses.isEmpty)
          TmPanel(
            padding: const EdgeInsets.all(18),
            child: Text(
              l.noAddressYet,
              style: tmH2,
              textAlign: TextAlign.center,
            ),
          )
        else
          for (final a in addresses) _AddressCard(address: a, locale: locale),
      ],
    );
  }
}

class _AddressCard extends ConsumerWidget {
  const _AddressCard({required this.address, required this.locale});

  final Address address;
  final String locale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final a = address;
    final card = TmPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Text(
                '${a.governorate.name} · ${locale == 'ar' ? a.city.name_ar : a.city.name_en}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              if (a.is_default)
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
                    l.defaultAddress,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${a.full_name}\n${a.address}\n${ltrIso(a.phone)}',
            style: tmBody,
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 9,
            runSpacing: 9,
            children: [
              if (!a.is_default)
                TmButton(
                  label: l.setAsDefaultAddress,
                  style: TmButtonStyle.outline,
                  expand: false,
                  height: 44,
                  onPressed: () => _confirmSetDefault(context, ref, a),
                ),
              TmButton(
                label: l.edit,
                style: TmButtonStyle.outline,
                expand: false,
                height: 44,
                onPressed: () => _openAddressForm(context, existing: a),
              ),
              TmButton(
                label: l.remove,
                style: TmButtonStyle.danger,
                expand: false,
                height: 44,
                onPressed: () => _confirmDelete(context, ref, a),
              ),
            ],
          ),
        ],
      ),
    );
    if (!a.is_default) return card;
    // web `.ac-book.on`: a yellow bar on top of the default address
    return ClipRRect(
      borderRadius: BorderRadius.circular(17),
      child: Stack(
        children: [
          card,
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(height: 5, color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}

Future<void> _confirmSetDefault(
  BuildContext context,
  WidgetRef ref,
  Address address,
) async {
  final l = context.l10n;
  final ok = await showConfirmDialog(
    context,
    title: l.setAsDefaultAddress,
    message: l.setAsDefaultAddressWarning,
    confirmLabel: l.set,
    cancelLabel: l.cancel,
    destructive: false,
  );
  if (!ok) return;
  try {
    await ref.read(addressesProvider.notifier).setDefault(address.id);
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_errorMessage(e, context))));
    }
  }
}

Future<void> _confirmDelete(
  BuildContext context,
  WidgetRef ref,
  Address address,
) async {
  final l = context.l10n;
  final ok = await showConfirmDialog(
    context,
    title: l.removeAddress,
    message: l.removeAddressWarning,
    confirmLabel: l.remove,
    cancelLabel: l.cancel,
  );
  if (!ok) return;
  try {
    await ref.read(addressesProvider.notifier).delete(address.id);
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_errorMessage(e, context))));
    }
  }
}

String _errorMessage(Object error, BuildContext context) {
  if (error is ApiException) return error.message;
  return context.l10n.somethingWentWrong;
}

void _openAddressForm(BuildContext context, {Address? existing}) {
  final l = context.l10n;
  showTmSheet<void>(
    context,
    title: existing == null
        ? l.addAddress
        : '${l.edit} ${l.webProfileAddresses}',
    child: _AddressFormSheet(existing: existing),
  );
}

class _AddressFormSheet extends ConsumerStatefulWidget {
  const _AddressFormSheet({this.existing});

  final Address? existing;

  @override
  ConsumerState<_AddressFormSheet> createState() => _AddressFormSheetState();
}

class _AddressFormSheetState extends ConsumerState<_AddressFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController = TextEditingController(
    text: widget.existing?.full_name,
  );
  late final TextEditingController _phoneController = TextEditingController(
    text: widget.existing?.phone,
  );
  late final TextEditingController _addressController = TextEditingController(
    text: widget.existing?.address,
  );

  int? _governorateId;
  int? _cityId;
  List<City> _cities = const [];
  bool _citiesLoading = false;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _governorateId = widget.existing?.governorate.id;
    _cityId = widget.existing?.city.id;
    if (_governorateId != null) {
      _loadCities(_governorateId!, preserveSelection: true);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _loadCities(
    int governorateId, {
    bool preserveSelection = false,
  }) async {
    setState(() {
      _citiesLoading = true;
      if (!preserveSelection) _cityId = null;
    });
    try {
      final cities = await ref
          .read(addressesRepositoryProvider)
          .fetchCities(governorateId);
      setState(() {
        _cities = cities;
        _citiesLoading = false;
      });
    } catch (_) {
      setState(() {
        _cities = const [];
        _citiesLoading = false;
      });
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_governorateId == null) {
      setState(() => _error = context.l10n.selectGovernorateIsRequired);
      return;
    }
    if (_cityId == null) {
      setState(() => _error = context.l10n.selectCityIsRequired);
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final repository = ref.read(addressesRepositoryProvider);
      if (widget.existing == null) {
        await repository.createAddress(
          fullName: _nameController.text.trim().isEmpty
              ? null
              : _nameController.text.trim(),
          phone: _phoneController.text.trim().isEmpty
              ? null
              : _phoneController.text.trim(),
          governorateId: _governorateId!,
          cityId: _cityId!,
          address: _addressController.text.trim(),
        );
      } else {
        await repository.updateAddress(
          id: widget.existing!.id,
          fullName: _nameController.text.trim().isEmpty
              ? null
              : _nameController.text.trim(),
          phone: _phoneController.text.trim().isEmpty
              ? null
              : _phoneController.text.trim(),
          governorateId: _governorateId!,
          cityId: _cityId!,
          address: _addressController.text.trim(),
        );
      }
      await ref.read(addressesProvider.notifier).refresh();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() {
        _submitting = false;
        _error = _errorMessage(e, context);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final governoratesAsync = ref.watch(_addressGovernoratesProvider);
    final isAr = ref.watch(localeProvider).languageCode == 'ar';

    const gap = SizedBox(height: 14);
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              label: l.profileFullName,
              hint: l.enterYourFullName,
              controller: _nameController,
              textInputAction: TextInputAction.next,
              // optional in the web schema but required by the API
              validator: (v) {
                final t = v?.trim() ?? '';
                if (t.isEmpty) return l.fullNameRequired;
                return t.length > 120 ? l.nameMaxLength : null;
              },
            ),
            gap,
            Directionality(
              textDirection: TextDirection.ltr,
              child: AppTextField(
                label: l.profilePhoneNumber,
                hint: l.tmAccountPhonePh,
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                validator: (v) {
                  final t = v?.trim() ?? '';
                  if (t.isEmpty) return l.phoneRequired;
                  return t.length > 20 ? l.phoneNumberMaxLength : null;
                },
              ),
            ),
            gap,
            WebDropdown<int>(
              label: l.governorate,
              placeholder: l.tmCheckoutPickGovernorate,
              isLoading: governoratesAsync.isLoading,
              value: _governorateId,
              items: [
                for (final g
                    in governoratesAsync.value ?? const <Governorate>[])
                  DropdownMenuItem(value: g.id, child: Text(g.name)),
              ],
              onChanged: (value) {
                setState(() => _governorateId = value);
                if (value != null) _loadCities(value);
              },
            ),
            gap,
            WebDropdown<int>(
              label: l.city,
              placeholder: l.selectCity,
              isLoading: _citiesLoading,
              value: _cityId,
              items: [
                for (final c in _cities)
                  DropdownMenuItem(
                    value: c.id,
                    child: Text(isAr ? c.name_ar : c.name_en),
                  ),
              ],
              onChanged: (value) => setState(() => _cityId = value),
            ),
            gap,
            AppTextField(
              label: l.profileFullAddress,
              hint: l.profileFullAddressPlaceholder,
              controller: _addressController,
              maxLines: 3,
              validator: (v) {
                final trimmed = v?.trim() ?? '';
                if (trimmed.isEmpty) return l.theAddressIsRequired;
                if (trimmed.length < 12) {
                  return l.theAddressMustBeMoreThen12Character;
                }
                if (trimmed.length > 255) return l.addressMax255;
                return null;
              },
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    _error!,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.error,
                    ),
                  ),
                ),
              ),
            gap,
            TmButton(
              label: widget.existing == null ? l.createAddress : l.saveChanges,
              loading: _submitting,
              onPressed: _submitting ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}

final _addressGovernoratesProvider = FutureProvider<List<Governorate>>((ref) {
  return ref.watch(addressesRepositoryProvider).fetchGovernorates();
});
