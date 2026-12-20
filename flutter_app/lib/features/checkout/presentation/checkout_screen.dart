import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:url_launcher/url_launcher.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/device_state.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/format.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../../addresses/providers/addresses_provider.dart';
import '../../auth/presentation/auth_sheet.dart';
import '../../auth/providers/auth_provider.dart';
import '../../cart/data/cart_repository.dart';
import '../../cart/models/cart_item.dart';
import '../../cart/presentation/cart_sheet.dart';
import '../../cart/presentation/reminder_opt.dart';
import '../../cart/providers/cart_provider.dart';
import '../../services/data/services_repository.dart';
import '../../services/models/service.dart';
import '../../settings/data/public_settings_repository.dart';
import '../data/checkout_math.dart';
import '../data/checkout_repository.dart';
import '../providers/checkout_draft.dart';
import '../providers/checkout_flow_provider.dart';
import 'checkout_widgets.dart';
import 'installment_section.dart';

final alignmentService = RegExp('align|زوايا|ميزانية', caseSensitive: false);
final _electrical = RegExp('electric|كهرب', caseSensitive: false);

/// Web `findService`: the priced branch service matching [re].
Service? findService(List<Service>? list, RegExp re) => list
    ?.where((s) => (re.hasMatch(s.slug) || re.hasMatch(s.name)) && s.price > 0)
    .firstOrNull;

/// Percent the way the approved copy writes it (Arabic-Indic digits in Arabic).
String localPercent(num n) =>
    NumberFormat('#.##', appLanguageCode == 'ar' ? 'ar' : 'en').format(n);

/// One-page checkout (web `Checkout.tsx`): your details, receiving method
/// (delivery or pickup + fitting at the branch), one optional add-on, then the
/// summary with coupon, totals, payment and confirm. Guests can order.
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _code = TextEditingController();
  final _minDay = dayFrom(DateTime.now(), 1);
  Map<String, String> _errors = const {};
  String? _instError;
  bool _sending = false;
  bool _finishing = false;
  bool _cartBusy = false;
  String? _govApplied;

  MapPref get _draft => ref.read(checkoutDraftProvider.notifier);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _seed());
  }

  @override
  void dispose() {
    for (final c in [_name, _phone, _address, _code]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Fill the fields from the stored draft, else from the signed-in customer.
  void _seed() {
    if (!mounted) return;
    final d = ref.read(checkoutDraftProvider);
    final c = ref.read(customerProvider);
    void put(TextEditingController ctrl, Object? draft, String? fallback) {
      final v = draft as String? ?? (ctrl.text.isEmpty ? fallback : null);
      if (v != null && ctrl.text != v) ctrl.text = v;
    }

    put(_name, d['customer_name'], c?.name);
    put(_phone, d['customer_phone'], c?.phone);
    put(_address, d['shipping_address'], null);
  }

  /// Show [value] in the coupon field (after the frame: never during build).
  void _showCode(String? value) {
    if (value == null || _code.text == value) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _code.text != value) _code.text = value;
    });
  }

  void _toast(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  Future<void> _cart(Future<String?> Function(CartNotifier c) action) async {
    setState(() => _cartBusy = true);
    final error = await action(ref.read(cartProvider.notifier));
    if (!mounted) return;
    setState(() => _cartBusy = false);
    if (error != null) _toast(error);
  }

  String _error(String? code) => switch (code) {
    null => '',
    'phone' => context.l10n.tmCheckoutErrPhoneInvalid,
    'address' => context.l10n.tmCheckoutAddressShort,
    'slots' => context.l10n.tmCheckoutNoSlots,
    _ => context.l10n.tmCheckoutRequired,
  };

  Widget _field(String label, Widget child, [String? error]) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 5),
      child,
      if (error != null)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            _error(error),
            style: const TextStyle(fontSize: 14, color: tmDanger),
          ),
        ),
    ],
  );

  Widget _step(String n, String title) => Row(
    children: [
      Container(
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(n, style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
      const SizedBox(width: 9),
      Expanded(
        child: Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
      ),
    ],
  );

  /// Web `.tm-selected` toggle button.
  Widget _choice(String label, bool selected, VoidCallback onTap) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: Container(
      constraints: const BoxConstraints(minHeight: 46),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: selected ? const Color(0xFFFFF6D9) : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: selected ? AppColors.primary : const Color(0xFFD2D2D2),
          width: selected ? 2 : 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (selected) ...[
            const TmIcon(TmIcons.check, size: 16),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(localeProvider).languageCode;
    ref.listen(checkoutDraftProvider, (_, _) => _seed());
    ref.listen(customerProvider, (_, _) => _seed());

    final cartAsync = ref.watch(cartProvider);
    final cart = cartAsync.value;
    final title = AppScaffold(title: l.tmCartCheckout);
    if (_finishing || cart == null) {
      return AppScaffold(
        title: title.title,
        body: Center(
          child: Text(_finishing ? l.tmCheckoutFinishing : l.tmCheckoutLoading),
        ),
      );
    }
    if (cart.items.isEmpty) {
      return AppScaffold(
        title: title.title,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l.tmCheckoutEmpty,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              TmButton(
                label: l.tmCheckoutBrowse,
                expand: false,
                onPressed: () => context.go('/store'),
              ),
            ],
          ),
        ),
      );
    }

    final d = ref.watch(checkoutDraftProvider);
    final settings = ref.watch(publicSettingsProvider).value;
    final isLogged = ref.watch(isLoggedInProvider);
    final customer = ref.watch(customerProvider);
    final notifier = ref.read(cartProvider.notifier);
    final offer = notifier.appliedOffer;
    final welcome = ref.watch(welcomeOfferProvider).value;
    final coupon = ref.watch(couponProvider);
    final governorates = ref.watch(governoratesProvider).value;
    final branches = ref.watch(checkoutBranchesProvider).value;
    final methods = ref.watch(paymentMethodsProvider).value;
    final inst = ref.watch(installmentInfoProvider).value;
    final flow = ref.watch(checkoutFlowProvider);
    final addresses = isLogged ? ref.watch(addressesProvider).value : null;

    final branch = d['type'] == 'basra';
    final day = '${d['day'] ?? ''}'.compareTo(_minDay) >= 0
        ? d['day'] as String
        : _minDay;
    final branchId =
        d['branch_id'] as int? ??
        (branches?.where((b) => b.is_main).firstOrNull ?? branches?.firstOrNull)
            ?.id;
    final slotsAsync = branch && branchId != null
        ? ref.watch(checkoutSlotsProvider((branchId: branchId, day: day)))
        : null;
    final slots = slotsAsync?.value;
    final time = slots == null || slots.isEmpty
        ? null
        : slots.contains(d['time'])
        ? d['time'] as String
        : slots.first;
    final services = branch ? ref.watch(servicesProvider).value : null;

    final bankMethod = methods?.where((m) => m.driver == 'bank_transfer');
    final canInstall =
        (bankMethod?.isNotEmpty ?? false) && (inst?.enabled ?? false);
    final picked = d['payment_method'] as String?;
    final pay =
        picked != null &&
            ((methods?.any((m) => m.name == picked) ?? false) ||
                (picked == 'installment' && canInstall))
        ? picked
        : methods?.firstOrNull?.name;
    final isInstallment = pay == 'installment';

    // money: shipping and fitting are never charged together
    final gov = governorates
        ?.where((g) => g.id == d['governorate_id'])
        .firstOrNull;
    final tyreLines = cart.items
        .where((i) => i.product.type == 'tire')
        .toList();
    final tyres = tyreLines.fold(0, (n, i) => n + i.quantity);
    final fitFee = settings?.installationFeePerTire ?? 0;
    final off = offer?.discount ?? 0;
    final ship = branch ? 0 : gov?.shipping_fee;
    num totalWith([int extraTyres = 0, num extraAmount = 0]) => checkoutTotal(
      subtotal: cart.subtotal,
      discount: off,
      shipping: ship,
      branch: branch,
      tyres: tyres + extraTyres,
      feePerTyre: fitFee,
      extra: extraAmount,
    );
    final fit = fittingFee(branch: branch, tyres: tyres, feePerTyre: fitFee);
    final total = totalWith();
    final minPercent = inst?.minDownPercent ?? 30;
    final minDown = (total * minPercent / 100).ceil();
    final down = flow.downPayment == 0 ? minDown : flow.downPayment;
    final months = flow.installmentMonths == 0
        ? (inst?.months.firstOrNull ?? 6)
        : flow.installmentMonths;

    // a code that depends on the governorate is checked again once one is picked
    final govSig = offer == null || branch || gov == null
        ? null
        : '${offer.offer.code}|${gov.id}|${cart.subtotal}';
    if (govSig != null && govSig != _govApplied) {
      _govApplied = govSig;
      final code = offer!.offer.code;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => notifier.applyOffer(code, governorateId: gov!.id),
      );
    }

    // ── the one optional add-on ──
    final gauge = settings?.addonProduct;
    CartItem? lineOf(Object? id) =>
        cart.items.where((i) => i.product_id == id).firstOrNull;
    final service = !branch
        ? null
        : tyreLines.isNotEmpty
        ? findService(services, alignmentService)
        : cart.items.every((i) => i.product.type == 'battery')
        ? findService(services, _electrical)
        : null;
    final stored = d['addon'] as Map?;
    // an accepted add-on only counts while the cart still shows it
    final addon =
        stored != null &&
            switch (stored['kind']) {
              'set' => lineOf(stored['id'])?.quantity == 4,
              'gauge' => lineOf(stored['id']) != null,
              'service' => service?.id == stored['id'],
              _ => false,
            }
        ? stored
        : null;
    final single = tyreLines.length == 1 ? tyreLines.first : null;
    final sig = cart.items
        .map((i) => '${i.product_id}:${i.quantity}')
        .join(',');
    final skipped = d['skipOffer'] == sig;
    final Map? suggestion = service != null
        ? {'kind': 'service', 'id': service.id}
        : gauge != null && lineOf(gauge.id) != null
        ? null // the gauge is already in the cart: nothing more is offered
        : single != null && tyres <= 2 && single.product.stock >= 4
        ? {'kind': 'set', 'id': single.product_id, 'prev': single.quantity}
        : gauge != null &&
              tyreLines.isNotEmpty &&
              gauge.stock > 0 &&
              gauge.price > 0
        ? {'kind': 'gauge', 'id': gauge.id}
        : null;
    final shown = addon ?? (skipped ? null : suggestion);

    void accept(Map a) {
      if (a['kind'] == 'set') {
        _cart((c) => c.updateQuantity(lineOf(a['id'])!.id, 4));
      }
      if (a['kind'] == 'gauge') _cart((c) => c.addProduct(a['id'] as int, 1));
      _draft.patch({'addon': a});
    }

    void undo(Map a) {
      final line = lineOf(a['id']);
      if (a['kind'] == 'set' && line != null) {
        _cart((c) => c.updateQuantity(line.id, a['prev'] as int));
      }
      if (a['kind'] == 'gauge' && line != null) {
        _cart((c) => c.removeItem(line.id));
      }
      _draft.patch({'addon': null});
    }

    Widget? offerCard() {
      if (shown == null) return null;
      final added = addon != null;
      final note = ship == null ? l.tmCheckoutBeforeShipping : null;
      void onAction() => accept(shown);
      void onRemove() => undo(shown);
      void onPass() => _draft.patch({'skipOffer': sig});
      if (shown['kind'] == 'service' && service != null) {
        return OfferCard(
          tag: l.tmCheckoutOfferOptional,
          added: added,
          busy: _cartBusy,
          note: note,
          title: service.name,
          sub: tyreLines.isNotEmpty
              ? l.tmCheckoutOfferAlignSub
              : l.tmCheckoutOfferElectricSub,
          image: service.image_url,
          price: formatIqd(service.price),
          priceNote: l.tmCheckoutOfferPayAtBranch,
          before: formatIqd(total),
          after: formatIqd(total + service.price),
          action: l.tmCheckoutOfferAdd,
          onAction: onAction,
          onRemove: onRemove,
          onPass: onPass,
        );
      }
      if (shown['kind'] == 'set') {
        final line = lineOf(shown['id']);
        if (line == null) return null;
        final n = 4 - (shown['prev'] as int);
        final size = cartProductSizes[line.product_id] ?? '';
        final each = '$n × ${formatIqd(line.unit_price)}';
        return OfferCard(
          tag: l.tmCheckoutOfferOptional,
          added: added,
          busy: _cartBusy,
          note: note,
          title: added ? line.product.name : l.tmCheckoutOfferSetTitle,
          sub: [line.product.name, if (size.isNotEmpty) size].join(' · '),
          image: line.product.primary_image,
          price: added ? each : formatIqd(line.unit_price * n),
          priceNote: added ? null : '($each)',
          before: formatIqd(
            added ? totalWith(-n, -n * line.unit_price) : total,
          ),
          after: formatIqd(added ? total : totalWith(n, n * line.unit_price)),
          action: l.tmCheckoutOfferAddSame(n),
          onAction: onAction,
          onRemove: onRemove,
          onPass: onPass,
        );
      }
      if (shown['kind'] == 'gauge' && gauge != null) {
        // shortcut: a percent coupon is not re-estimated for the preview, the summary shows the real figure once added
        return OfferCard(
          tag: l.tmCheckoutOfferOptional,
          added: added,
          busy: _cartBusy,
          note: note,
          title: gauge.name,
          sub: l.tmCheckoutOfferGaugeSub,
          image: gauge.image,
          price: added
              ? '1 × ${formatIqd(gauge.price)}'
              : formatIqd(gauge.price),
          before: formatIqd(added ? total - gauge.price : total),
          after: formatIqd(added ? total : total + gauge.price),
          action: l.tmCheckoutOfferAdd,
          onAction: onAction,
          onRemove: onRemove,
          onPass: onPass,
        );
      }
      return null;
    }

    // ── coupon (inside the summary) ──
    final active = offer != null;
    _showCode(active ? offer.offer.code : (_code.text.isEmpty ? coupon : null));
    void applyCoupon() {
      if (active) {
        ref.read(couponProvider.notifier).set(null);
        notifier.removeOffer();
        _code.clear();
        return;
      }
      final c = _code.text.trim().toUpperCase();
      if (c.isEmpty) return;
      ref.read(couponProvider.notifier).set(c);
      notifier.applyOffer(c, governorateId: branch ? null : gov?.id);
    }

    String payLabel(String driver) => driver == 'cod'
        ? (branch ? l.tmCheckoutCashBranch : l.tmCheckoutCashDelivery)
        : paymentMethodLabel(driver);
    final onlyMethod = methods?.length == 1 && !canInstall
        ? methods!.first
        : null;

    Future<void> submit() async {
      final name = _name.text.trim();
      final phone = _phone.text.trim();
      final errs = checkoutErrors(
        name: name,
        phone: phone,
        branch: branch,
        branchId: branchId,
        governorateId: gov?.id,
        address: _address.text,
        time: time,
        validPhone: isValidIraqiPhone,
      );
      if (pay == null) errs['payment'] = 'required';
      setState(() => _errors = errs);
      if (errs.isNotEmpty) return _toast(_error(errs.values.first));
      if (isInstallment) {
        final proof = flow.proofPath;
        final err = down < minDown || down >= total
            ? l.invalidDownPayment(minPercent)
            : proof == null
            ? l.proofRequired
            : await File(proof).length() > 5 * 1024 * 1024
            ? l.proofTooLarge
            : null;
        if (!mounted) return;
        setState(() => _instError = err);
        if (err != null) return _toast(err);
      }
      setState(() => _sending = true);
      final repo = ref.read(checkoutRepositoryProvider);
      final bookingAt = branch ? baghdadIso(day, time!) : null;
      try {
        final order = await repo.createOrder(
          type: branch ? 'basra' : 'delivery',
          paymentMethod: pay!,
          customerName: name,
          customerPhone: phone,
          locale: lang,
          offerCode: offer?.offer.code,
          governorateId: gov?.id,
          shippingAddress: _address.text.trim(),
          branchId: branchId,
          bookingAt: bookingAt,
          downPayment: down,
          installmentMonths: months,
          proofPath: flow.proofPath,
        );
        if (!mounted) return;
        setState(() => _finishing = true);
        final extra = <String, dynamic>{
          'id': order.id,
          'reference': order.reference,
          'booking_at': ?bookingAt,
        };
        // the accepted branch service is a booking linked to this order, at the same visit
        if (branch && addon?['kind'] == 'service' && service != null) {
          try {
            final bookingId = await repo.bookService(
              branchId: branchId!,
              serviceId: service.id,
              orderId: order.id,
              scheduledAt: bookingAt!,
              customerName: name,
              customerPhone: phone,
              locale: lang,
            );
            extra['service'] = {
              'id': service.id,
              'name': service.name,
              'price': service.price,
              'booking_id': bookingId,
            };
          } on DioException catch (e) {
            final err = e.error;
            if (mounted) {
              _toast(
                l.tmCheckoutServiceNotBooked(
                  err is ApiException ? err.message : '',
                ),
              );
            }
          }
        }
        ref.read(orderExtraProvider.notifier).set(extra);
        ref.read(couponProvider.notifier).set(null);
        _draft.clear();
        ref.invalidate(checkoutFlowProvider);
        notifier.removeOffer();
        await notifier.refresh(); // the order emptied the server cart
        final payment = await repo.fetchPayment(order.id);
        final url = Uri.tryParse(payment?.redirect_url ?? '');
        if (payment?.gateway.driver == 'paymob' && url != null) {
          try {
            await launchUrl(url, mode: LaunchMode.externalApplication);
          } catch (_) {
            // never block the confirmation on the payment redirect
          }
        }
        if (context.mounted) context.go('/order-confirmation/${order.id}');
      } on DioException catch (e) {
        final err = e.error;
        if (!mounted) return;
        setState(() => _sending = false);
        _toast(err is ApiException ? err.message : l.tmCheckoutFailed);
      }
    }

    final bankRows = [
      (l.bankName, inst?.bank['bank_name']),
      (l.accountName, inst?.bank['account_name']),
      (l.accountNumber, inst?.bank['account_number']),
      ('IBAN', inst?.bank['iban']),
    ].where((r) => r.$2 != null).toList();
    const gap = SizedBox(height: 14);
    final card = offerCard();

    return AppScaffold(
      title: isLogged && (customer?.name ?? '').isNotEmpty
          ? l.tmCheckoutTitleFor(customer!.name)
          : l.tmCheckoutTitle,
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.gutter),
        children: [
          if (!isLogged)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 6,
                children: [
                  Text(l.tmCheckoutHaveAccount, style: tmSmall),
                  TmLink(
                    label: l.tmCheckoutLogin,
                    onTap: () => showAuthSheet(context),
                  ),
                ],
              ),
            ),
          TmPanel(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _step(l.tmCheckoutN1, l.tmCheckoutYourDetails),
                gap,
                _field(
                  l.tmCheckoutName,
                  TextField(
                    key: const Key('checkout-name'),
                    controller: _name,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.name],
                    decoration: InputDecoration(hintText: l.tmCheckoutNamePh),
                    onChanged: (v) => _draft.patch({'customer_name': v}),
                  ),
                  _errors['name'],
                ),
                gap,
                _field(
                  l.tmCheckoutPhone,
                  TextField(
                    key: const Key('checkout-phone'),
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    textDirection: TextDirection.ltr,
                    autofillHints: const [AutofillHints.telephoneNumber],
                    decoration: const InputDecoration(hintText: '07XXXXXXXXX'),
                    onChanged: (v) => _draft.patch({'customer_phone': v}),
                  ),
                  _errors['phone'],
                ),
              ],
            ),
          ),
          gap,
          TmPanel(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _step(l.tmCheckoutN2, l.tmCheckoutMethod),
                gap,
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _choice(l.tmCheckoutShip, !branch, () {
                          if (branch) {
                            _draft.patch({
                              'type': 'delivery',
                              'skipOffer': null,
                            });
                          }
                        }),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _choice(
                          tyres > 0
                              ? l.tmCheckoutBranchFit
                              : l.tmCheckoutBranchPickup,
                          branch,
                          () {
                            if (!branch) {
                              _draft.patch({
                                'type': 'basra',
                                'skipOffer': null,
                              });
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                gap,
                if (branch) ...[
                  _field(
                    l.tmCheckoutBranch,
                    WebDropdown<int>(
                      label: null,
                      placeholder: l.tmCheckoutBranch,
                      isLoading: branches == null,
                      value: branchId,
                      items: [
                        for (final b in branches ?? const [])
                          DropdownMenuItem(value: b.id, child: Text(b.name)),
                      ],
                      onChanged: (v) => _draft.patch({'branch_id': v}),
                    ),
                    _errors['branch'],
                  ),
                  gap,
                  _field(
                    l.tmCheckoutDay,
                    InkWell(
                      onTap: () async {
                        final min = DateTime.parse(_minDay);
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime.parse(day),
                          firstDate: min,
                          lastDate: min.add(const Duration(days: 60)),
                        );
                        if (picked != null) {
                          _draft.patch({'day': dayFrom(picked, 0)});
                        }
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(),
                        child: LtrText(day),
                      ),
                    ),
                  ),
                  gap,
                  _field(
                    l.tmCheckoutHour,
                    WebDropdown<String>(
                      label: null,
                      placeholder: slotsAsync?.isLoading ?? true
                          ? l.tmCheckoutLoading
                          : l.tmCheckoutNoSlots,
                      isLoading: slotsAsync?.isLoading ?? true,
                      value: time,
                      items: [
                        for (final s in slots ?? const <String>[])
                          DropdownMenuItem(value: s, child: LtrText(s)),
                      ],
                      onChanged: (slots?.isEmpty ?? true)
                          ? null
                          : (v) => _draft.patch({'time': v}),
                    ),
                    _errors['time'],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    [
                      l.tmCheckoutSlotNote,
                      if (tyres > 0 && fitFee > 0)
                        l.tmCheckoutFitNote(
                          lang == 'ar'
                              ? '${NumberFormat('#,##0', 'ar').format(fitFee)} د.ع'
                              : formatIqd(fitFee),
                        ),
                    ].join(' '),
                    style: tmSmall,
                  ),
                ] else ...[
                  if (addresses != null && addresses.isNotEmpty) ...[
                    _field(
                      l.tmCheckoutSaved,
                      WebDropdown<int>(
                        label: null,
                        placeholder: l.tmCheckoutSavedPick,
                        value: null,
                        items: [
                          for (final a in addresses)
                            DropdownMenuItem(
                              value: a.id,
                              child: Text(
                                '${a.governorate.name} · ${a.address}',
                              ),
                            ),
                        ],
                        onChanged: (id) {
                          final a = addresses
                              .where((x) => x.id == id)
                              .firstOrNull;
                          if (a == null) return;
                          _draft.patch({
                            'governorate_id': a.governorate.id,
                            'shipping_address': a.address,
                          });
                        },
                      ),
                    ),
                    gap,
                  ],
                  _field(
                    l.tmCheckoutGovernorate,
                    WebDropdown<int>(
                      key: const Key('checkout-governorate'),
                      label: null,
                      placeholder: l.tmCheckoutGovernoratePick,
                      isLoading: governorates == null,
                      value: gov?.id,
                      items: [
                        for (final g in governorates ?? const [])
                          DropdownMenuItem(value: g.id, child: Text(g.name)),
                      ],
                      onChanged: (v) => _draft.patch({'governorate_id': v}),
                    ),
                    _errors['governorate'],
                  ),
                  gap,
                  _field(
                    l.tmCheckoutAddress,
                    TextField(
                      key: const Key('checkout-address'),
                      controller: _address,
                      maxLength: 255,
                      autofillHints: const [AutofillHints.fullStreetAddress],
                      decoration: InputDecoration(
                        hintText: l.tmCheckoutAddressPh,
                        counterText: '',
                      ),
                      onChanged: (v) => _draft.patch({'shipping_address': v}),
                    ),
                    _errors['address'],
                  ),
                  if (gov != null) ...[
                    const SizedBox(height: 8),
                    // the API has no per-governorate figure: 3 working days as web
                    Text(l.tmCheckoutDeliveryDays(3), style: tmSmall),
                  ],
                ],
              ],
            ),
          ),
          gap,
          if (card != null) ...[
            card,
            gap,
          ] else if (skipped && suggestion != null) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(l.tmCheckoutOfferNone, style: tmSmall),
                TmButton(
                  label: l.tmCheckoutOfferShow,
                  style: TmButtonStyle.outline,
                  expand: false,
                  onPressed: () => _draft.patch({'skipOffer': null}),
                ),
              ],
            ),
            gap,
          ],
          ReminderOpt(phone: _phone.text),
          gap,
          TmPanel(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    FlowTitle(l.tmCheckoutSummary),
                    FlowLink(
                      l.tmCheckoutEditCart,
                      onTap: () => showCartSheet(context),
                    ),
                  ],
                ),
                gap,
                for (final i in cart.items) ...[
                  FlowItem(
                    image: i.product.primary_image,
                    name: i.product.name,
                    size: cartProductSizes[i.product_id] ?? '',
                    detail: '${i.quantity} × ${formatIqd(i.unit_price)}',
                    total: formatIqd(i.total),
                    action:
                        i.product_id == gauge?.id && addon?['kind'] != 'gauge'
                        ? TmLink(
                            label: l.tmCheckoutRemoveGauge,
                            onTap: () {
                              if (!_cartBusy) _cart((c) => c.removeItem(i.id));
                            },
                          )
                        : null,
                  ),
                  gap,
                ],
                if (addon?['kind'] == 'service' && service != null) ...[
                  FlowRow(
                    '${service.name} (${l.tmCheckoutOfferPayAtBranch})',
                    formatIqd(service.price),
                  ),
                  gap,
                ],
                Text(
                  l.tmCheckoutCoupon,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _code,
                        readOnly: active,
                        textDirection: TextDirection.ltr,
                        decoration: InputDecoration(
                          hintText: welcome?.code ?? 'MAX5',
                        ),
                        onSubmitted: (_) => applyCoupon(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TmButton(
                      label: active
                          ? l.tmCheckoutCouponRemove
                          : l.tmCheckoutCouponApply,
                      style: TmButtonStyle.dark,
                      expand: false,
                      onPressed: applyCoupon,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  active
                      ? offer.offer.code == welcome?.code
                            ? l.tmCheckoutCouponAppliedWelcome(
                                localPercent(welcome!.discountPercent),
                              )
                            : l.tmCheckoutCouponApplied(offer.offer.title)
                      // the API message, e.g. "first order only"
                      : notifier.applyOfferError ??
                            (welcome?.eligible ?? false
                                ? l.tmCheckoutCouponHint(
                                    welcome!.code,
                                    localPercent(welcome.discountPercent),
                                  )
                                : l.tmCheckoutCouponHintNext),
                  style: tmSmall.copyWith(
                    color: active
                        ? tmOk
                        : notifier.applyOfferError != null
                        ? tmDanger
                        : null,
                  ),
                ),
                gap,
                FlowRow(l.tmCheckoutSubtotal, formatIqd(cart.subtotal)),
                gap,
                FlowRow(
                  l.tmCheckoutDiscount +
                      (off > 0 ? ' · ${offer!.offer.code}' : ''),
                  off > 0 ? '− ${formatIqd(off)}' : formatIqd(0),
                  ok: off > 0,
                ),
                gap,
                FlowRow(
                  l.tmCheckoutShipping,
                  branch
                      ? l.tmCheckoutFromBranch
                      : ship == null
                      ? l.tmCheckoutPickGovernorate
                      : ship > 0
                      ? formatIqd(ship)
                      : l.tmCheckoutFree,
                ),
                if (branch && tyres > 0) ...[
                  gap,
                  FlowRow(
                    l.tmCheckoutFitting,
                    fit > 0 ? formatIqd(fit) : l.tmCheckoutFree,
                  ),
                ],
                gap,
                FlowRow(
                  key: const Key('checkout-total'),
                  ship == null ? l.tmCheckoutBeforeShipping : l.tmCheckoutTotal,
                  formatIqd(total),
                  sum: true,
                ),
                gap,
                if (onlyMethod != null)
                  FlowRow(l.tmCheckoutPayment, payLabel(onlyMethod.driver))
                else ...[
                  Text(
                    l.tmCheckoutPayment,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  for (final m in methods ?? const []) ...[
                    _choice(
                      payLabel(m.driver),
                      pay == m.name,
                      () => _draft.patch({'payment_method': m.name}),
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (canInstall)
                    _choice(
                      l.payInInstallments,
                      isInstallment,
                      () => _draft.patch({'payment_method': 'installment'}),
                    ),
                  if (methods != null && methods.isEmpty)
                    Text(l.noPaymentMethodsAvailable, style: tmSmall),
                ],
                if (isInstallment && inst != null) ...[
                  InstallmentSection(info: inst, total: total),
                  if (_instError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        _instError!,
                        style: const TextStyle(fontSize: 14, color: tmDanger),
                      ),
                    ),
                ],
                if (!isInstallment &&
                    pay != null &&
                    pay == bankMethod?.firstOrNull?.name) ...[
                  gap,
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF6DE),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final r in bankRows)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(r.$1, style: tmSmall),
                              Flexible(
                                child: SelectableText(
                                  r.$2!,
                                  textDirection: TextDirection.ltr,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        if (bankRows.isEmpty)
                          Text(l.bankDetailsUnavailable, style: tmSmall),
                        Text(l.tmCheckoutBankAfter, style: tmSmall),
                      ],
                    ),
                  ),
                ],
                if (onlyMethod == null) ...[
                  gap,
                  FlowRow(
                    isInstallment
                        ? l.tmCheckoutDueInstallment
                        : pay == 'cod'
                        ? (branch
                              ? l.tmCheckoutDueBranch
                              : l.tmCheckoutDueDelivery)
                        : l.tmCheckoutDueNow,
                    formatIqd(isInstallment ? down : total),
                  ),
                ],
                gap,
                TmButton(
                  key: const Key('checkout-confirm'),
                  label: _sending ? l.tmCheckoutSending : l.tmCheckoutConfirm,
                  onPressed: _sending ? null : submit,
                ),
                if (pay == 'paymob') ...[
                  const SizedBox(height: 8),
                  Text(
                    l.tmCheckoutPaymobNote,
                    textAlign: TextAlign.center,
                    style: tmSmall,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
