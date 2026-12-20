import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/device_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../../checkout/presentation/checkout_widgets.dart';
import '../../settings/data/public_settings_repository.dart';
import '../data/cart_repository.dart';
import '../models/cart_item.dart';
import '../providers/cart_provider.dart';
import 'reminder_opt.dart';

/// The cart as a bottom sheet (web cart drawer), for "add to cart" elsewhere.
Future<void> showCartSheet(BuildContext context) => showTmSheet<void>(
  context,
  title: context.l10n.tmCartTitle,
  child: const CartContent(inSheet: true),
);

/// Web `CartDrawer`: lines with quantity, the add-on suggestion, coupon,
/// total before shipping, reminder consent, checkout and continue buttons.
class CartContent extends ConsumerStatefulWidget {
  const CartContent({super.key, this.inSheet = false});
  final bool inSheet;

  @override
  ConsumerState<CartContent> createState() => _CartContentState();
}

class _CartContentState extends ConsumerState<CartContent> {
  final _code = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  /// Show [value] in the coupon field (after the frame: never during build).
  void _showCode(String? value) {
    if (value == null || _code.text == value) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _code.text != value) _code.text = value;
    });
  }

  Future<void> _run(Future<String?> Function(CartNotifier cart) action) async {
    setState(() => _busy = true);
    final error = await action(ref.read(cartProvider.notifier));
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) {
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(error)));
    }
  }

  void _coupon(bool active) {
    final cart = ref.read(cartProvider.notifier);
    final code = _code.text.trim().toUpperCase();
    if (active) {
      ref.read(couponProvider.notifier).set(null);
      cart.removeOffer();
      _code.clear();
    } else if (code.isNotEmpty) {
      ref.read(couponProvider.notifier).set(code);
      _run((c) async {
        await c.applyOffer(code);
        return null; // the message is shown under the field
      });
    }
  }

  void _leave(String? to) {
    final router = GoRouter.of(context);
    final path = router.routerDelegate.currentConfiguration.uri.path;
    if (widget.inSheet) Navigator.of(context).pop();
    if (to == '/checkout') {
      if (!path.startsWith('/checkout')) router.push('/checkout');
    } else if (to != null) {
      router.go(to);
    }
  }

  Widget _line(CartItem i) {
    final l = context.l10n;
    final p = i.product;
    final size = cartProductSizes[p.id] ?? '';
    final cart = ref.read(cartProvider.notifier);
    Widget step(String sign, VoidCallback? onTap) => SizedBox(
      width: 45,
      height: 45,
      child: OutlinedButton(
        onPressed: _busy ? null : onTap,
        style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
        child: Text(sign, style: const TextStyle(fontSize: 18)),
      ),
    );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          FlowImage(p.primary_image, color: Colors.white),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    text: p.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                    children: [
                      if (size.isNotEmpty)
                        TextSpan(
                          // isolate the size as LTR inside the Arabic line
                          text:
                              ' · ${String.fromCharCode(0x2066)}$size${String.fromCharCode(0x2069)}',
                          style: const TextStyle(fontWeight: FontWeight.w400),
                        ),
                    ],
                  ),
                ),
                Text.rich(
                  TextSpan(
                    text: '${i.quantity} × ${formatIqd(i.unit_price)} = ',
                    style: const TextStyle(fontSize: 14),
                    children: [
                      TextSpan(
                        text: formatIqd(i.total),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
                if (!p.in_stock)
                  TmStockTag(inStock: false, label: l.tmCartUnavailable),
                const SizedBox(height: 8),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    step(
                      '−',
                      () => _run(
                        (_) => i.quantity > 1
                            ? cart.updateQuantity(i.id, i.quantity - 1)
                            : cart.removeItem(i.id),
                      ),
                    ),
                    SizedBox(
                      width: 34,
                      child: Text(
                        '${i.quantity}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    step(
                      '+',
                      i.quantity >= p.stock
                          ? null
                          : () => _run(
                              (_) => cart.updateQuantity(i.id, i.quantity + 1),
                            ),
                    ),
                    FlowLink(
                      l.tmCartRemove,
                      color: AppColors.ink,
                      underline: false,
                      onTap: _busy
                          ? null
                          : () => _run((_) => cart.removeItem(i.id)),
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

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cartAsync = ref.watch(cartProvider);
    final cart = cartAsync.value;
    if (cart == null) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final notifier = ref.read(cartProvider.notifier);
    final offer = notifier.appliedOffer;
    final active = offer != null;
    final coupon = ref.watch(couponProvider);
    _showCode(active ? offer.offer.code : (_code.text.isEmpty ? coupon : null));
    // the one-tap add-on (pressure gauge) for a cart with tyres
    final gauge = ref.watch(publicSettingsProvider).value?.addonProduct;
    final suggest =
        gauge != null &&
        gauge.stock > 0 &&
        gauge.price > 0 &&
        cart.items.any((i) => i.product.type == 'tire') &&
        !cart.items.any((i) => i.product_id == gauge.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final i in cart.items) _line(i),
        if (cart.items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(l.tmCartEmpty, style: const TextStyle(fontSize: 16)),
          )
        else ...[
          if (suggest)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  FlowImage(gauge.image, width: 48, height: 48),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          gauge.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(l.tmCheckoutOfferGaugeSub, style: tmSmall),
                        Text(
                          formatIqd(gauge.price),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                  TmButton(
                    label: l.tmCardAddToCart,
                    style: TmButtonStyle.outline,
                    expand: false,
                    fontSize: 14,
                    onPressed: _busy
                        ? null
                        : () => _run((c) => c.addProduct(gauge.id, 1)),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _code,
                  readOnly: active,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(hintText: l.tmCartCoupon),
                  onSubmitted: (_) => _coupon(active),
                ),
              ),
              const SizedBox(width: 8),
              TmButton(
                label: active ? l.tmCartRemoveCoupon : l.tmCartApply,
                style: TmButtonStyle.outline,
                expand: false,
                onPressed: _busy ? null : () => _coupon(active),
              ),
            ],
          ),
          if (active || notifier.applyOfferError != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                active
                    ? l.tmCartDiscount(formatIqd(offer.discount))
                    : notifier.applyOfferError!,
                style: const TextStyle(fontSize: 14, color: Color(0xFF733600)),
              ),
            ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(l.tmCartBeforeShipping)),
              const SizedBox(width: 12),
              Text(
                formatIqd(active ? offer.total : cart.subtotal),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const ReminderOpt(),
          const SizedBox(height: 12),
          TmButton(
            label: l.tmCartCheckout,
            onPressed: () => _leave('/checkout'),
          ),
        ],
        const SizedBox(height: 10),
        TmButton(
          label: l.tmCartContinue,
          style: TmButtonStyle.outline,
          onPressed: () {
            final path = GoRouter.of(context)
                .routerDelegate
                .currentConfiguration
                .uri
                .path;
            _leave(
              !widget.inSheet ||
                      cart.items.isEmpty ||
                      path.startsWith('/checkout')
                  ? '/store'
                  : null,
            );
          },
        ),
      ],
    );
  }
}
