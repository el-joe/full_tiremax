import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_client.dart';
import '../../../core/providers/device_state.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../../auth/providers/auth_provider.dart';
import '../../cart/data/cart_repository.dart';
import '../../cart/providers/cart_provider.dart';
import '../../checkout/providers/checkout_draft.dart';
import '../../product/data/product_repository.dart';
import '../../services/presentation/tm_page_bits.dart';
import '../providers/notifications_provider.dart';

/// Web `/notifications` (`Alerts.tsx`): this device's stock / price alerts
/// with their manage sheets, plus the account notifications when signed in.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsState();
}

class _NotificationsState extends ConsumerState<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    _sync();
  }

  /// Alerts made on another device (same account / guest token) are added to
  /// this device's list.
  Future<void> _sync() async {
    try {
      final res = await ref.read(apiClientProvider).get('product-alerts');
      final list = (res.data as Map)['data'] as List<dynamic>;
      for (final a in list.whereType<Map>()) {
        final pid = (a['product_id'] as num?)?.toInt();
        if (pid == null || !mounted) continue;
        if (ref.read(alertsProvider).containsKey(pid)) continue;
        final p = await ref.read(productRepositoryProvider).fetchProduct(pid);
        if (!mounted) return;
        ref
            .read(alertsProvider.notifier)
            .put(
              pid,
              SavedAlert(
                id: (a['id'] as num?)?.toInt(),
                kind: '${a['type'] ?? 'stock'}',
                name: p.name,
                size: productSize(p),
                image: productImage(p) ?? '',
              ),
            );
      }
    } catch (_) {
      // API down or no guest token yet: the device list stands
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final alerts = ref.watch(alertsProvider);
    final isLogged = ref.watch(isLoggedInProvider);
    return TmPage(
      title: l.tmPagesAlertsTitle,
      onRefresh: () async {
        await _sync();
        if (isLogged)
          await ref.read(notificationsListProvider.notifier).refresh();
      },
      children: [
        TmPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l.tmPagesAlertsIntro,
                style: tmBody,
                textAlign: TextAlign.center,
              ),
              if (alerts.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    l.tmPagesAlertsEmpty,
                    style: tmBody,
                    textAlign: TextAlign.center,
                  ),
                ),
              for (final e in alerts.entries)
                Container(
                  margin: const EdgeInsets.only(top: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F6F7),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      InkWell(
                        onTap: () => context.push('/product/${e.key}'),
                        child: AlertProduct(alert: e.value),
                      ),
                      const SizedBox(height: 10),
                      TmButton(
                        label: l.tmAlertActive,
                        style: TmButtonStyle.outline,
                        height: 44,
                        onPressed: () => _manageOne(context, e.key),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 14),
              Center(
                child: TmButton(
                  label: l.tmPagesAlertsManage,
                  style: TmButtonStyle.dark,
                  expand: false,
                  onPressed: () => showTmSheet<void>(
                    context,
                    title: l.tmPagesAlertsManageTitle,
                    child: _ManageAll(
                      onManage: (pid) => _manageOne(context, pid),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (isLogged) const _AccountNotes(),
        const TmRecent(gutter: 0),
      ],
    );
  }
}

void _manageOne(BuildContext context, int productId) {
  final l = context.l10n;
  final kind = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(alertsProvider)[productId]?.kind;
  showTmSheet<void>(
    context,
    title: kind == 'price' ? l.tmAlertPrice : l.tmAlertStock,
    child: _ManageOne(productId: productId),
  );
}

/// Picture + name + LTR size + which alert is on (web `.rxprod`).
class AlertProduct extends StatelessWidget {
  const AlertProduct({super.key, required this.alert});

  final SavedAlert alert;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Row(
      children: [
        AppNetworkImage(
          url: alert.image,
          width: 75,
          height: 75,
          fit: BoxFit.contain,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                // size stays LTR inside the Arabic line
                '${alert.name} ${ltrIso(alert.size)}',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              Text(
                alert.kind == 'price'
                    ? l.tmPagesAlertsPrice
                    : l.tmPagesAlertsStock,
                style: const TextStyle(fontSize: 13, color: AppColors.muted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One alert: what it does, cancel / ok.
class _ManageOne extends ConsumerStatefulWidget {
  const _ManageOne({required this.productId});

  final int productId;

  @override
  ConsumerState<_ManageOne> createState() => _ManageOneState();
}

class _ManageOneState extends ConsumerState<_ManageOne> {
  bool _busy = false;
  bool _failed = false;

  Future<void> _cancel(SavedAlert a) async {
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      if (a.id != null) {
        await ref.read(apiClientProvider).delete('product-alerts/${a.id}');
      }
    } on DioException catch (e) {
      // already closed on the server (sent or deleted) is fine; anything else keeps the alert listed
      if (e.response?.statusCode != 404) {
        if (mounted) {
          setState(() {
            _busy = false;
            _failed = true;
          });
        }
        return;
      }
    }
    ref.read(alertsProvider.notifier).remove(widget.productId);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final a = ref.watch(alertsProvider)[widget.productId];
    if (a == null) return const SizedBox(height: 24);
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F6F7),
              borderRadius: BorderRadius.circular(14),
            ),
            child: AlertProduct(alert: a),
          ),
          const SizedBox(height: 12),
          Text(
            l.tmAlertDone,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: Color(0xFF146744),
            ),
          ),
          Text(
            a.kind == 'price' ? l.tmAlertDonePrice : l.tmAlertDoneStock,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: AppColors.muted),
          ),
          if (_failed)
            Text(
              l.tmPagesAlertsCancelFailed,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Color(0xFFA12716)),
            ),
          const SizedBox(height: 14),
          ButtonRow([
            TmButton(
              label: l.tmAlertCancel,
              style: TmButtonStyle.outline,
              loading: _busy,
              onPressed: _busy ? null : () => _cancel(a),
            ),
            TmButton(
              label: l.tmAlertOk,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ]),
        ],
      ),
    );
  }
}

/// "Reminders and alerts": abandoned-cart WhatsApp reminder + the alert list.
class _ManageAll extends ConsumerWidget {
  const _ManageAll({required this.onManage});

  final void Function(int productId) onManage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final alerts = ref.watch(alertsProvider);
    final remind = ref.watch(remindProvider);
    final consent = remind['consent'] == true;
    final hasCart =
        (ref.watch(cartProvider).value?.items ?? const []).isNotEmpty;
    final isLogged = ref.watch(isLoggedInProvider);
    void save({required bool consent, String? phone}) {
      final tel = phone ?? '${remind['phone'] ?? ''}';
      ref.read(remindProvider.notifier).set({'consent': consent, 'phone': tel});
      // best effort, as in the cart: the reminder is optional
      ref
          .read(cartRepositoryProvider)
          .setReminder(
            consent: consent,
            phone: tel,
            locale: ref.read(localeProvider).languageCode,
          )
          .catchError((_) {});
    }

    const bold = TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink);
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.tmPagesAlertsCartTitle, style: bold),
          if (hasCart) ...[
            CheckboxListTile(
              value: consent,
              onChanged: (v) => save(consent: v ?? false),
              title: Text(l.tmPagesAlertsCartRemind),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: AppColors.ink,
            ),
            if (consent && !isLogged)
              TextFormField(
                initialValue: '${remind['phone'] ?? ''}',
                keyboardType: TextInputType.phone,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(hintText: l.tmPagesAlertsCartPhone),
                onFieldSubmitted: (v) => save(consent: true, phone: v.trim()),
                onTapOutside: (_) => FocusScope.of(context).unfocus(),
                onEditingComplete: () => FocusScope.of(context).unfocus(),
                onChanged: (v) => ref.read(remindProvider.notifier).set({
                  'consent': true,
                  'phone': v.trim(),
                }),
              ),
          ] else
            Text(l.tmPagesAlertsCartEmpty, style: tmMuted),
          const SizedBox(height: 6),
          Text(
            l.tmPagesAlertsCartNote,
            style: const TextStyle(fontSize: 13, color: AppColors.muted),
          ),
          const Divider(height: 28, color: AppColors.navBorder),
          Text(l.tmPagesAlertsProductsTitle, style: bold),
          if (alerts.isEmpty)
            Text(l.tmPagesAlertsEmpty, style: tmMuted)
          else
            for (final e in alerts.entries)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: TmButton(
                  label:
                      '${e.value.name} ${ltrIso(e.value.size)} · ${l.tmPagesAlertsManageOne}',
                  style: TmButtonStyle.outline,
                  fontSize: 14,
                  onPressed: () {
                    Navigator.of(context).pop();
                    onManage(e.key);
                  },
                ),
              ),
        ],
      ),
    );
  }
}

/// Account notifications (signed-in only): tap marks one read.
class _AccountNotes extends ConsumerWidget {
  const _AccountNotes();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final notes = ref.watch(notificationsListProvider).value ?? const [];
    final notifier = ref.read(notificationsListProvider.notifier);
    return TmPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Text(l.tmPagesAlertsAccount, style: tmH2),
              if (notes.any((n) => !n.is_read))
                InkWell(
                  onTap: notifier.markAllRead,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      l.tmPagesAlertsMarkAll,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                        decoration: TextDecoration.underline,
                        decorationColor: AppColors.primary,
                        decorationThickness: 2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (notes.isEmpty) Text(l.tmPagesAlertsNoAccount, style: tmBody),
          for (final n in notes)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Material(
                color: n.is_read
                    ? const Color(0xFFF5F6F7)
                    : const Color(0xFFFFF7DF),
                borderRadius: BorderRadius.circular(14),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: n.is_read ? null : () => notifier.markRead(n.id),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text.rich(
                          TextSpan(
                            text: n.title,
                            children: [
                              if (!n.is_read)
                                TextSpan(
                                  text: '  ${l.tmPagesAlertsUnread}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF695017),
                                  ),
                                ),
                            ],
                          ),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          n.body,
                          style: const TextStyle(color: AppColors.ink),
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
