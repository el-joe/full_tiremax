import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../../services/presentation/tm_page_bits.dart';
import '../../settings/data/public_settings_repository.dart';
import '../data/contact_repository.dart';

/// Web `/contact`: the dark branch card (address + map, phone, WhatsApp,
/// email) and the question form (`POST contact-messages`).
class ContactScreen extends ConsumerWidget {
  const ContactScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final s = ref.watch(publicSettingsProvider).value;
    final branch = ref.watch(mainBranchProvider);
    final address = (branch?.address ?? '').isNotEmpty
        ? branch!.address
        : s?.address ?? '';
    final map = branch != null && branch.latitude != 0 && branch.longitude != 0
        ? 'https://www.google.com/maps?q=${branch.latitude},${branch.longitude}'
        : null;
    void open(String url) =>
        launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

    const white = TextStyle(color: Colors.white);
    Widget link(String label, String url, {bool ltr = false}) => Align(
      alignment: AlignmentDirectional.centerStart,
      child: InkWell(
        onTap: () => open(url),
        child: Text(
          label,
          textDirection: ltr ? TextDirection.ltr : null,
          style: const TextStyle(
            fontSize: 16,
            height: 1.9,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
            decoration: TextDecoration.underline,
            decorationColor: AppColors.primary,
          ),
        ),
      ),
    );
    final blocks = <List<Widget>>[
      [
        Text(
          (branch?.name ?? '').isNotEmpty
              ? branch!.name
              : l.tmPagesContactBranch,
          style: tmH2.merge(white),
        ),
        if (address.isNotEmpty)
          Text(address, style: tmBody.copyWith(color: const Color(0xFFEEEEEE))),
        if (map != null) link(l.tmPagesContactMap, map),
      ],
      if (s != null && s.sitePhone.isNotEmpty)
        [
          Text(l.tmPagesContactPhone, style: tmH3.merge(white)),
          link(
            s.sitePhone,
            'tel:${s.sitePhone.replaceAll(RegExp(r'\s'), '')}',
            ltr: true,
          ),
        ],
      if (s != null &&
          (s.whatsappNumber.isNotEmpty || s.whatsappUrl.isNotEmpty))
        [
          Text(l.tmPagesContactWhatsapp, style: tmH3.merge(white)),
          if (s.whatsappNumber.isNotEmpty)
            LtrText(
              s.whatsappNumber,
              style: tmBody.copyWith(color: const Color(0xFFEEEEEE)),
            ),
          const SizedBox(height: 4),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: WaButton(label: l.tmPagesWa),
          ),
        ],
      if (s != null && s.siteEmail.isNotEmpty)
        [
          Text(l.tmPagesContactEmail, style: tmH3.merge(white)),
          link(s.siteEmail, 'mailto:${s.siteEmail}', ltr: true),
        ],
    ];

    return TmPage(
      title: l.tmPagesContactTitle,
      children: [
        Text(l.tmPagesContactTitle, style: tmH1),
        Container(
          padding: const EdgeInsets.all(26),
          decoration: BoxDecoration(
            color: AppColors.ink,
            borderRadius: BorderRadius.circular(17),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, b) in blocks.indexed) ...[
                if (i > 0)
                  const Padding(
                    padding: EdgeInsets.only(top: 19, bottom: 20),
                    child: Divider(height: 1, color: Color(0xFF424242)),
                  ),
                ...b,
              ],
            ],
          ),
        ),
        const ContactForm(),
      ],
    );
  }
}

/// Web `ContactForm`: name, phone, topic, message; then the "sent" panel.
class ContactForm extends ConsumerStatefulWidget {
  const ContactForm({super.key});

  @override
  ConsumerState<ContactForm> createState() => _ContactFormState();
}

class _ContactFormState extends ConsumerState<ContactForm> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _message = TextEditingController();
  int _topic = 0;
  Map<String, String> _errors = const {};
  String? _failure;
  bool _sending = false;
  bool _sent = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _submit(String subject) async {
    final errs = {
      'name': ?ContactValidator.name(_name.text),
      'phone': ?ContactValidator.phone(_phone.text),
      'message': ?ContactValidator.message(_message.text),
    };
    setState(() {
      _errors = errs;
      _failure = null;
    });
    if (errs.isNotEmpty) return;
    setState(() => _sending = true);
    try {
      await ref
          .read(contactRepositoryProvider)
          .sendMessage(
            name: _name.text,
            phone: _phone.text,
            subject: subject,
            message: _message.text,
          );
      if (!mounted) return;
      _name.clear();
      _phone.clear();
      _message.clear();
      setState(() => _sent = true);
    } on DioException catch (e) {
      final err = ApiException.fromDioException(e);
      if (!mounted) return;
      setState(() {
        // field messages of a 422 go under their fields
        _errors = {
          if (err.statusCode == 422)
            for (final f in (err.errors ?? const {}).entries)
              if (f.value.isNotEmpty) f.key: f.value.first,
        };
        _failure = err.message;
      });
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final topics = [
      l.tmPagesContactTopicsSize,
      l.tmPagesContactTopicsBattery,
      l.tmPagesContactTopicsOrder,
      l.tmPagesContactTopicsBooking,
      l.tmPagesContactTopicsOther,
    ];
    if (_sent) {
      return TmPanel(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.tmPagesContactSentTitle, style: tmH2),
            const SizedBox(height: 12),
            Text(l.tmPagesContactSentText, style: tmBody),
            const SizedBox(height: 12),
            TmButton(
              label: l.tmPagesContactAnother,
              style: TmButtonStyle.outline,
              onPressed: () => setState(() => _sent = false),
            ),
          ],
        ),
      );
    }
    const err = TextStyle(fontSize: 14, color: Color(0xFFB42318));
    Widget field(String label, Widget input, [String? key]) => Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 5),
          input,
          if (_errors[key] != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(_errors[key]!, style: err),
            ),
        ],
      ),
    );
    return TmPanel(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.tmPagesContactFormTitle, style: tmH2),
          const SizedBox(height: 12),
          Text(l.tmPagesContactFormNote, style: tmBody),
          field(
            l.tmPagesContactName,
            TextField(
              key: const Key('contact-name'),
              controller: _name,
              maxLength: 75,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              decoration: InputDecoration(
                hintText: l.tmPagesContactNamePh,
                counterText: '',
              ),
            ),
            'name',
          ),
          field(
            l.tmPagesContactPhoneField,
            TextField(
              key: const Key('contact-phone'),
              controller: _phone,
              keyboardType: TextInputType.phone,
              textDirection: TextDirection.ltr,
              textAlign: Directionality.of(context) == TextDirection.rtl
                  ? TextAlign.right
                  : TextAlign.left,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.telephoneNumber],
              decoration: const InputDecoration(hintText: '07XXXXXXXXX'),
            ),
            'phone',
          ),
          field(
            l.tmPagesContactSubject,
            WebDropdown<int>(
              label: null,
              placeholder: l.tmPagesContactSubject,
              value: _topic,
              items: [
                for (final (i, t) in topics.indexed)
                  DropdownMenuItem(value: i, child: Text(t)),
              ],
              onChanged: (i) => setState(() => _topic = i ?? 0),
            ),
            'subject',
          ),
          field(
            l.tmPagesContactMessage,
            TextField(
              key: const Key('contact-message'),
              controller: _message,
              minLines: 4,
              maxLines: 8,
              maxLength: 600,
              decoration: InputDecoration(
                hintText: l.tmPagesContactMessagePh,
                counterText: '',
              ),
            ),
            'message',
          ),
          if (_failure != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_failure!, style: err),
            ),
          const SizedBox(height: 12),
          TmButton(
            label: _sending ? l.tmPagesContactSending : l.tmPagesContactSend,
            onPressed: _sending ? null : () => _submit(topics[_topic]),
          ),
        ],
      ),
    );
  }
}
