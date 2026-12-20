import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/device_state.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../../auth/providers/auth_provider.dart';
import '../../checkout/presentation/checkout_widgets.dart';
import '../../checkout/providers/checkout_draft.dart';
import '../data/cart_repository.dart';
import '../providers/cart_provider.dart';

/// Cart-reminder consent + the "reminders and alerts" sheet (web `ReminderOpt`).
/// [phone] = the number typed at checkout; without it a guest is asked here.
class ReminderOpt extends ConsumerWidget {
  const ReminderOpt({super.key, this.phone});
  final String? phone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final remind = ref.watch(remindProvider);
    final consent = remind['consent'] == true;
    final saved = '${remind['phone'] ?? ''}';
    final typed = phone != null && isValidIraqiPhone(phone!) ? phone! : '';

    void save(bool consent, String phone) {
      ref.read(remindProvider.notifier).set({
        'consent': consent,
        'phone': phone,
      });
      // best effort: the reminder is optional and must never block the cart
      ref
          .read(cartRepositoryProvider)
          .setReminder(
            consent: consent,
            phone: phone,
            locale: ref.read(localeProvider).languageCode,
          )
          .catchError((Object _) {});
    }

    // consent given before the number was typed: send it once it is complete
    if (consent && typed.isNotEmpty && typed != saved) {
      WidgetsBinding.instance.addPostFrameCallback((_) => save(true, typed));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Check(
          value: consent,
          onChanged: (v) => save(v, typed.isNotEmpty ? typed : saved),
        ),
        if (consent && !ref.watch(isLoggedInProvider) && phone == null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: TextFormField(
              initialValue: saved,
              keyboardType: TextInputType.phone,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(hintText: l.tmCartRemindPhone),
              onFieldSubmitted: (v) => save(true, v.trim()),
              onTapOutside: (_) =>
                  FocusManager.instance.primaryFocus?.unfocus(),
              onChanged: (v) {
                if (isValidIraqiPhone(v.trim())) save(true, v.trim());
              },
            ),
          ),
        TmButton(
          label: l.tmCartRemindPreview,
          style: TmButtonStyle.outline,
          expand: false,
          onPressed: () => showTmSheet<void>(
            context,
            title: l.tmCartRemindTitle,
            child: _Preview(save: save, typed: typed),
          ),
        ),
      ],
    );
  }
}

class _Check extends StatelessWidget {
  const _Check({required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => onChanged(!value),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            height: 24,
            child: Checkbox(
              value: value,
              activeColor: AppColors.ink,
              onChanged: (v) => onChanged(v ?? false),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              context.l10n.tmCartRemindCart,
              style: const TextStyle(fontSize: 15),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Preview extends ConsumerWidget {
  const _Preview({required this.save, required this.typed});
  final void Function(bool consent, String phone) save;
  final String typed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final remind = ref.watch(remindProvider);
    final consent = remind['consent'] == true;
    final cart = ref.watch(cartProvider).value;
    final items = cart?.items ?? const [];
    final offer = ref.read(cartProvider.notifier).appliedOffer;
    final alerts = ref.watch(alertsProvider);
    const bold = TextStyle(fontSize: 16, fontWeight: FontWeight.w700);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.tmCartRemindAbandoned, style: bold),
        if (items.isEmpty)
          Text(l.tmCartRemindNoCart)
        else
          _Check(
            value: consent,
            onChanged: (v) =>
                save(v, typed.isNotEmpty ? typed : '${remind['phone'] ?? ''}'),
          ),
        Text(l.tmCartRemindBeforeOrder, style: tmSmall),
        if (items.isNotEmpty && consent)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.whatsappSubtle,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.tmCartRemindFrom, style: bold.copyWith(color: tmOk)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    [
                      l.tmCartRemindStill,
                      for (final i in items)
                        '${i.product.name} ${cartProductSizes[i.product_id] ?? ''} × ${i.quantity}',
                      '${l.tmCartRemindBeforeShipping} ${formatIqd(offer?.total ?? cart!.subtotal)}',
                    ].join('\n'),
                    style: const TextStyle(fontSize: 15, height: 1.7),
                  ),
                ),
                const SizedBox(height: 8),
                TmButton(
                  label: l.tmCartRemindRestore,
                  style: TmButtonStyle.outline,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        const Divider(height: 29, color: AppColors.border),
        Text(l.tmCartRemindAlerts, style: bold),
        if (alerts.isEmpty)
          Text(l.tmCartRemindNoAlerts)
        else
          for (final e in alerts.entries)
            TmLink(
              label:
                  '${e.value.name} ${e.value.size} · ${l.tmCartRemindManage}',
              onTap: () {
                final router = GoRouter.of(context);
                Navigator.of(context).pop();
                router.push('/product/${e.key}');
              },
            ),
      ],
    );
  }
}
