import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../core/providers/device_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/format.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/product/models/product.dart';
import '../../l10n/l10n.dart';
import '../widgets/shimmer_box.dart';
import '../widgets/tm_widgets.dart';

/// Out-of-stock or price-less products can be viewed but never bought (web
/// `canBuy`): no buy buttons, no instalments.
bool canBuy(Product p) => p.in_stock && p.stock > 0 && p.effective_price > 0;

/// "بلغني لما يتوفر" (not buyable) / "نبهني لو السعر نزل" (buyable) button of
/// the web `AlertButton`; shows "تنبيه مفعّل · إدارة" once subscribed and opens
/// [showProductAlertSheet].
class TmAlertButton extends ConsumerWidget {
  const TmAlertButton({
    super.key,
    required this.product,
    this.expand = true,
    this.fontSize = 14,
    this.style = TmButtonStyle.outline,
    this.height = AppSpacing.buttonHeight,
  });

  final Product product;
  final bool expand;
  final double fontSize;

  /// `outline` on cards, `primary` in the product pin bar.
  final TmButtonStyle style;
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final saved = ref.watch(alertsProvider).containsKey(product.id);
    return TmButton(
      label: saved
          ? l.tmAlertActive
          : (canBuy(product) ? l.tmAlertPrice : l.tmAlertStock),
      style: style,
      expand: expand,
      height: height,
      fontSize: fontSize,
      onPressed: () => showProductAlertSheet(context, product),
    );
  }
}

/// Stock / price alert sheet (web `ProductAlert` dialog): consent + WhatsApp
/// number (asked from guests only), or the active alert with "cancel".
/// Talks to `POST product-alerts` / `DELETE product-alerts/{id}` and keeps
/// the device list in [alertsProvider].
Future<void> showProductAlertSheet(BuildContext context, Product product) =>
    showTmSheet<void>(
      context,
      title: canBuy(product)
          ? context.l10n.tmAlertPrice
          : context.l10n.tmAlertStock,
      child: _AlertBody(product: product),
    );

class _AlertBody extends ConsumerStatefulWidget {
  const _AlertBody({required this.product});
  final Product product;

  @override
  ConsumerState<_AlertBody> createState() => _AlertBodyState();
}

class _AlertBodyState extends ConsumerState<_AlertBody> {
  final _phone = TextEditingController();
  bool _busy = false;
  String? _error;
  String? _info;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  void _fail(Object e) {
    final api = e is DioException ? e.error : null;
    // 5xx bodies can carry server internals: show the API message for 4xx only
    final message = api is ApiException && (api.statusCode ?? 500) < 500
        ? api.message
        : context.l10n.tmAlertError;
    setState(() {
      _busy = false;
      _error = message;
    });
  }

  Future<void> _subscribe(String kind) async {
    final p = widget.product;
    final customer = ref.read(customerProvider);
    final tel = (customer?.phone ?? '').isNotEmpty
        ? customer!.phone
        : _phone.text;
    if (!isValidIraqiPhone(tel)) {
      return setState(() => _error = context.l10n.tmAlertPhoneInvalid);
    }
    setState(() => _busy = true);
    try {
      final res = await ref
          .read(apiClientProvider)
          .post(
            'product-alerts',
            data: {
              'product_id': p.id,
              'type': kind,
              'phone': normalizeIraqiPhone(tel),
              if ((customer?.name ?? '').isNotEmpty) 'name': customer!.name,
            },
          );
      final data = res.data is Map ? (res.data as Map)['data'] : null;
      ref
          .read(alertsProvider.notifier)
          .put(
            p.id,
            SavedAlert(
              id: data is Map ? (data['id'] as num?)?.toInt() : null,
              kind: kind,
              name: p.name,
              size: productSize(p),
              image: productImage(p) ?? '',
            ),
          );
      if (mounted) {
        setState(() {
          _busy = false;
          _error = _info = null;
        });
      }
    } catch (e) {
      if (mounted) _fail(e);
    }
  }

  Future<void> _cancel(SavedAlert saved) async {
    setState(() => _busy = true);
    try {
      if (saved.id != null) {
        await ref.read(apiClientProvider).delete('product-alerts/${saved.id}');
      }
    } catch (e) {
      // 404 = already sent and closed on the server: just forget it here
      if (!(e is DioException && e.response?.statusCode == 404)) {
        if (mounted) _fail(e);
        return;
      }
    }
    ref.read(alertsProvider.notifier).remove(widget.product.id);
    if (mounted) {
      setState(() {
        _busy = false;
        _error = null;
        _info = context.l10n.tmAlertCancelled;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = widget.product;
    final kind = canBuy(p) ? 'price' : 'stock';
    final saved = ref.watch(alertsProvider)[p.id];
    final size = productSize(p);
    final hasAccountPhone =
        (ref.watch(customerProvider)?.phone ?? '').isNotEmpty;
    const small = TextStyle(fontSize: 14, color: AppColors.muted);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            AppNetworkImage(
              url: productImage(p),
              width: 64,
              height: 64,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (size.isNotEmpty)
                    LtrText(
                      size,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  Text(
                    kind == 'price'
                        ? formatIqd(p.effective_price)
                        : (p.effective_price > 0
                              ? l.tmAlertUnavailable
                              : l.tmAlertPriceSoon),
                    style: small,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (saved != null) ...[
          Text(
            l.tmAlertDone,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF146744),
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            saved.kind == 'price' ? l.tmAlertDonePrice : l.tmAlertDoneStock,
            textAlign: TextAlign.center,
            style: small,
          ),
        ] else ...[
          if (_info != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                _info!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          Text(
            size.isNotEmpty ? l.tmAlertAskSize : l.tmAlertAsk,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16),
          ),
          // a signed-in customer is alerted on the account's number (web)
          if (!hasAccountPhone) ...[
            const SizedBox(height: 12),
            Text(
              l.tmAlertPhone,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              textDirection: TextDirection.ltr,
              autofillHints: const [AutofillHints.telephoneNumber],
              decoration: const InputDecoration(hintText: '07XX XXX XXXX'),
            ),
          ],
          const SizedBox(height: 8),
          Text(l.tmAlertNote, textAlign: TextAlign.center, style: small),
        ],
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Color(0xFFA12716)),
            ),
          ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: saved != null
                  ? TmButton(
                      label: l.tmAlertCancel,
                      style: TmButtonStyle.outline,
                      loading: _busy,
                      onPressed: () => _cancel(saved),
                    )
                  : TmButton(
                      label: l.tmAlertAgree,
                      loading: _busy,
                      onPressed: () => _subscribe(kind),
                    ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TmButton(
                label: saved != null ? l.tmAlertOk : l.tmShellClose,
                style: saved != null
                    ? TmButtonStyle.primary
                    : TmButtonStyle.outline,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
