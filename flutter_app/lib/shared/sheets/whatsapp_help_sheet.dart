import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/providers/device_state.dart';
import '../../core/theme/app_colors.dart';
import '../../features/settings/data/public_settings_repository.dart';
import '../../l10n/l10n.dart';
import '../widgets/tm_widgets.dart';

/// Sentence the floating WhatsApp button sends while a page is open (web
/// `WaLead`). Every open page keeps its own sentence under an [Object] key
/// (its `State`); the newest page wins and popping it restores the one below.
class WaLeadNotifier extends Notifier<({String text, String? body})?> {
  // insertion-ordered: the last entry is the page on top
  final _pages = <Object, ({String text, String? body})>{};

  @override
  ({String text, String? body})? build() => _pages.values.lastOrNull;

  void put(Object page, String text, [String? body]) {
    _pages[page] = (text: text, body: body);
    state = _pages.values.lastOrNull;
  }

  /// Safe to call after the `ProviderScope` is gone (app shutdown, tests).
  void clear(Object page) {
    _pages.remove(page);
    if (ref.mounted) state = _pages.values.lastOrNull;
  }
}

final waLeadProvider =
    NotifierProvider<WaLeadNotifier, ({String text, String? body})?>(
      WaLeadNotifier.new,
    );

/// Message WhatsApp opens with (web `waText`): greeting + [lead] (or the
/// default sentence) + the saved car when [car] is given.
String whatsAppMessage(AppLocalizations l, {String? lead, TmCar? car}) =>
    l.tmHelpHello +
    (lead ?? l.tmHelpDefault) +
    (car == null ? '' : l.tmHelpMyCar(car.label));

/// WhatsApp help sheet (web `help()`): explains, previews the message and
/// opens `wa.me` with it. [lead] is the context sentence ("أريد أسأل عن …"),
/// [body] replaces the explanation; both default to the page's [waLeadProvider].
Future<void> showWhatsAppHelp(
  BuildContext context, {
  String? lead,
  String? body,
}) {
  // the car is mentioned on home, store and product pages only (web)
  final path =
      GoRouter.maybeOf(context)?.routerDelegate.currentConfiguration.uri.path ??
      '';
  final withCar =
      path == '/' || path.startsWith('/store') || path.startsWith('/product/');
  return showTmSheet<void>(
    context,
    title: context.l10n.tmHelpTitle,
    child: Consumer(
      builder: (context, ref, _) {
        final l = context.l10n;
        final page = ref.watch(waLeadProvider);
        final text = whatsAppMessage(
          l,
          lead: lead ?? page?.text,
          car: withCar ? ref.watch(myCarProvider) : null,
        );
        final number =
            ref.watch(publicSettingsProvider).value?.whatsappNumber ?? '';
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              body ?? page?.body ?? l.tmHelpBody,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, height: 1.65),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: AppColors.whatsappSubtle,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, height: 1.9),
              ),
            ),
            const SizedBox(height: 16),
            TmButton(
              label: l.tmHelpOpen,
              style: TmButtonStyle.whatsapp,
              expand: false,
              onPressed: number.isEmpty
                  ? null
                  : () => launchUrl(
                      Uri.https('wa.me', '/$number', {'text': text}),
                      mode: LaunchMode.externalApplication,
                    ),
            ),
            const SizedBox(height: 16),
            Text(
              l.tmHelpNote,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: AppColors.muted),
            ),
          ],
        );
      },
    ),
  );
}
