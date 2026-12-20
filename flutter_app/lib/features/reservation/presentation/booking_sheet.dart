import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/branch.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../../auth/providers/auth_provider.dart';
import '../../services/models/service.dart';
import '../../services/presentation/tm_page_bits.dart';
import '../data/reservation_repository.dart';

/// `yyyy-MM-dd` of today + [add] days (device timezone, as web).
String bookingDay(int add, {DateTime? now}) {
  final d = (now ?? DateTime.now()).add(Duration(days: add));
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${two(d.month)}-${two(d.day)}';
}

/// "10:00 ص" for an API `HH:mm[:ss]` slot.
String bookingHour(String time) {
  final p = time.split(':');
  final h = int.tryParse(p.first) ?? 0;
  final m = p.length > 1 ? p[1].padLeft(2, '0') : '00';
  final l = currentL10n;
  return '${h % 12 == 0 ? 12 : h % 12}:$m ${h >= 12 ? l.timePm : l.timeAm}';
}

/// The web's `createBooking` checks. Returns field (`name` / `phone` / `date`)
/// → message; empty when the booking can be sent. Guests must give a name and
/// an Iraqi mobile; the slot must be in the future.
Map<String, String> validateBooking({
  required bool isLogged,
  required String name,
  required String phone,
  required String? date,
  required String? time,
  DateTime? now,
}) {
  final l = currentL10n;
  final errs = <String, String>{};
  final at = date == null || time == null
      ? null
      : DateTime.tryParse('${date}T$time');
  if (at == null || !at.isAfter(now ?? DateTime.now())) {
    errs['date'] = l.bookingDateInPast;
  }
  if (!isLogged) {
    if (name.trim().isEmpty) errs['name'] = l.fullNameRequired;
    if (phone.trim().isEmpty) {
      errs['phone'] = l.phoneRequired;
    } else if (!isValidIraqiPhone(phone)) {
      errs['phone'] = l.phoneInvalid;
    }
  }
  return errs;
}

/// Booking dialog of the web (`Booking` in `Services.tsx`) as a bottom sheet:
/// one form (branch, name + phone for guests, day, hour), then the "pending
/// confirmation" summary in the same sheet.
Future<void> showBookingSheet(BuildContext context, Service service) =>
    showTmSheet<void>(context, child: BookingForm(service: service));

class BookingForm extends ConsumerStatefulWidget {
  const BookingForm({super.key, required this.service});

  final Service service;

  @override
  ConsumerState<BookingForm> createState() => _BookingFormState();
}

class _BookingFormState extends ConsumerState<BookingForm> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  Branch? _branch;
  String? _date;
  String? _time;
  List<TimeSlot> _slots = const [];
  bool _slotsLoading = false;
  bool _sending = false;
  Map<String, String> _errors = const {};
  String? _failure;
  BookingResult? _result;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _pickBranch(Branch b) {
    _branch = b;
    _setDate(_date ?? bookingDay(1));
  }

  Future<void> _setDate(String date) async {
    final branch = _branch;
    if (branch == null) return;
    setState(() {
      _date = date;
      _time = null;
      _slots = const [];
      _slotsLoading = true;
    });
    List<TimeSlot> slots = const [];
    try {
      slots = await ref
          .read(reservationRepositoryProvider)
          .fetchAvailableSlots(
            branchId: branch.id,
            date: date,
            serviceId: widget.service.id,
          );
    } catch (_) {}
    // a newer branch/day was picked while this one loaded
    if (!mounted || _date != date || _branch?.id != branch.id) return;
    final free = slots.where((s) => s.available).toList();
    setState(() {
      _slots = free;
      _slotsLoading = false;
      // like the web, the first free hour is already chosen
      _time = free.isEmpty ? null : free.first.time;
    });
  }

  Future<void> _pickDay() async {
    final today = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(_date ?? '') ?? today,
      firstDate: DateTime(today.year, today.month, today.day),
      lastDate: today.add(const Duration(days: 365)),
    );
    if (picked != null) _setDate(bookingDay(0, now: picked));
  }

  Future<void> _submit() async {
    final branch = _branch;
    if (branch == null || _sending) return;
    final isLogged = ref.read(isLoggedInProvider);
    final errs = validateBooking(
      isLogged: isLogged,
      name: _name.text,
      phone: _phone.text,
      date: _date,
      time: _time,
    );
    setState(() {
      _errors = errs;
      _failure = null;
    });
    if (errs.isNotEmpty) return;
    setState(() => _sending = true);
    try {
      final result = await ref
          .read(reservationRepositoryProvider)
          .createBooking(
            serviceId: widget.service.id,
            branchId: branch.id,
            scheduledAt: '${_date}T$_time',
            customerName: isLogged ? null : _name.text,
            customerPhone: isLogged ? null : _phone.text,
            locale: ref.read(localeProvider).languageCode,
          );
      ref.invalidate(bookingsListProvider);
      if (mounted) setState(() => _result = result);
    } catch (e) {
      // the API client wraps the server message in DioException.error
      final cause = e is DioException ? e.error : e;
      if (mounted) setState(() => _failure = errorMessage(cause ?? e));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = widget.service;
    final isLogged = ref.watch(isLoggedInProvider);
    final branches = ref.watch(reservationBranchesProvider).value ?? const [];
    if (_branch == null && branches.isNotEmpty) {
      final main = branches.firstWhere(
        (b) => b.is_main,
        orElse: () => branches.first,
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _branch == null) _pickBranch(main);
      });
    }
    final place = _branch == null ? '' : branchPlace(_branch!);
    final fee =
        '${formatIqd(s.price)} · ${l.tmPagesServicesMinutes(s.duration_minutes)}';
    const center = TextAlign.center;

    if (_result != null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.tmPagesBookPendingTitle, style: tmH2, textAlign: center),
            const SizedBox(height: 10),
            Text(s.name, style: tmH3.copyWith(fontSize: 17), textAlign: center),
            const SizedBox(height: 8),
            Text(place, style: tmBody, textAlign: center),
            const SizedBox(height: 8),
            Text(
              '${ltrIso(_date)} · ${_time == null ? '' : bookingHour(_time!)}',
              style: tmBody,
              textAlign: center,
            ),
            const SizedBox(height: 8),
            Text(fee, style: tmBody, textAlign: center),
            if (_result!.reference != null) ...[
              const SizedBox(height: 8),
              Text.rich(
                TextSpan(
                  text: '${l.tmPagesBookReference}: ',
                  children: [
                    TextSpan(
                      text: ltrIso(_result!.reference),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                style: tmBody,
                textAlign: center,
              ),
            ],
            const SizedBox(height: 14),
            TmButton(
              label: l.tmPagesBookDone,
              expand: false,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      );
    }

    Widget label(String text, Widget field, [String? error]) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          text,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 5),
        field,
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              error,
              style: const TextStyle(fontSize: 14, color: Color(0xFFB42318)),
            ),
          ),
      ],
    );
    const gap = SizedBox(height: 14);

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(s.name, style: tmH2, textAlign: center),
          const SizedBox(height: 6),
          Text(place, style: tmBody, textAlign: center),
          gap,
          ServiceFee(service: s),
          if (branches.length > 1) ...[
            gap,
            label(
              l.tmPagesBookBranch,
              WebDropdown<int>(
                label: null,
                placeholder: l.tmPagesBookBranch,
                value: _branch?.id,
                items: [
                  for (final b in branches)
                    DropdownMenuItem(value: b.id, child: Text(b.name)),
                ],
                onChanged: (id) =>
                    _pickBranch(branches.firstWhere((b) => b.id == id)),
              ),
            ),
          ],
          if (!isLogged) ...[
            gap,
            label(
              l.tmPagesBookName,
              TextField(
                key: const Key('booking-name'),
                controller: _name,
                maxLength: 75,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                decoration: InputDecoration(
                  hintText: l.tmPagesBookNamePh,
                  counterText: '',
                ),
              ),
              _errors['name'],
            ),
            gap,
            label(
              l.tmPagesBookPhone,
              TextField(
                key: const Key('booking-phone'),
                controller: _phone,
                maxLength: 15,
                keyboardType: TextInputType.phone,
                textDirection: TextDirection.ltr,
                // LTR digits that still start at the reading side of the page
                textAlign: Directionality.of(context) == TextDirection.rtl
                    ? TextAlign.right
                    : TextAlign.left,
                autofillHints: const [AutofillHints.telephoneNumber],
                inputFormatters: [
                  // Arabic-Indic digits typed on an Arabic keyboard → 0-9
                  TextInputFormatter.withFunction(
                    (_, v) => v.copyWith(
                      text: v.text.replaceAllMapped(
                        RegExp('[٠-٩]'),
                        (m) => '${m[0]!.codeUnitAt(0) - 1632}',
                      ),
                    ),
                  ),
                ],
                decoration: const InputDecoration(
                  hintText: '07XXXXXXXXX',
                  counterText: '',
                ),
              ),
              _errors['phone'],
            ),
          ],
          gap,
          label(
            l.tmPagesBookDay,
            InkWell(
              key: const Key('booking-day'),
              onTap: _pickDay,
              borderRadius: BorderRadius.circular(10),
              child: InputDecorator(
                decoration: const InputDecoration(
                  suffixIcon: Icon(Icons.calendar_today_outlined, size: 20),
                ),
                child: Text(
                  _date ?? '',
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.end,
                  style: const TextStyle(fontSize: 16, color: AppColors.ink),
                ),
              ),
            ),
          ),
          gap,
          label(
            l.tmPagesBookHour,
            WebDropdown<String>(
              label: null,
              placeholder: _slotsLoading ? '…' : l.tmPagesBookPickHour,
              value: _time,
              isLoading: _slotsLoading,
              items: [
                for (final t in _slots)
                  DropdownMenuItem(
                    value: t.time,
                    child: Text(bookingHour(t.time)),
                  ),
              ],
              onChanged: (t) => setState(() => _time = t),
            ),
            _errors['date'],
          ),
          if (_branch != null &&
              _date != null &&
              !_slotsLoading &&
              _slots.isEmpty) ...[
            gap,
            Text(
              l.tmPagesBookNoSlots,
              textAlign: center,
              style: tmMuted.copyWith(fontSize: 14),
            ),
          ],
          if (_failure != null) ...[
            gap,
            Text(
              _failure!,
              textAlign: center,
              style: const TextStyle(fontSize: 14, color: Color(0xFFB42318)),
            ),
          ],
          gap,
          TmButton(
            label: _sending ? l.tmPagesBookSending : l.tmPagesBookConfirm,
            onPressed: _sending || _branch == null ? null : _submit,
          ),
        ],
      ),
    );
  }
}

/// Price on one side, duration on the other (web `Fee`).
class ServiceFee extends StatelessWidget {
  const ServiceFee({super.key, required this.service});

  final Service service;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 12,
    children: [
      Text(
        formatIqd(service.price),
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
      ),
      Text(
        context.l10n.tmPagesServicesMinutes(service.duration_minutes),
        style: const TextStyle(fontSize: 14, color: Color(0xFF525252)),
      ),
    ],
  );
}
