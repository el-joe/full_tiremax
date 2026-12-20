import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_app/core/models/branch.dart';
import 'package:flutter_app/core/utils/format.dart';
import 'package:flutter_app/features/reservation/data/reservation_repository.dart';
import 'package:flutter_app/features/reservation/presentation/booking_sheet.dart';
import 'package:flutter_app/features/services/models/service.dart';
import 'package:flutter_app/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _json(String f) =>
    jsonDecode(File('test/fixtures/$f').readAsStringSync())
        as Map<String, dynamic>;

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  required bool rtl,
  List<Override> overrides = const [],
}) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        locale: Locale(rtl ? 'ar' : 'en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child!,
        ),
        home: home,
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

void main() {
  final branches = (_json('branches.json')['data'] as List)
      .map((e) => Branch.fromJson(e as Map<String, dynamic>))
      .toList();
  final services = (_json('services.json')['data'] as List)
      .map((e) => Service.fromJson(e as Map<String, dynamic>))
      .toList();
  for (final rtl in [false, true]) {
    final tag = rtl ? 'RTL' : 'LTR';

    testWidgets('Booking sheet form fits and validates ($tag)', (tester) async {
      // validation messages follow the app language, not the widget locale
      appLanguageCode = rtl ? 'ar' : 'en';
      addTearDown(() => appLanguageCode = 'ar');
      await _pump(
        tester,
        Scaffold(
          body: SingleChildScrollView(
            child: BookingForm(service: services.first),
          ),
        ),
        rtl: rtl,
        overrides: [
          reservationBranchesProvider.overrideWith((ref) async => branches),
          reservationRepositoryProvider.overrideWithValue(_FakeRepo()),
        ],
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      final l = AppLocalizations.of(tester.element(find.byType(BookingForm)));
      // the first free hour is chosen for the guest
      expect(find.text(bookingHour('09:00')), findsOneWidget);

      // a guest cannot book without a name and an Iraqi mobile
      final confirm = find.text(l.tmPagesBookConfirm);
      await tester.ensureVisible(confirm);
      await tester.tap(confirm);
      await tester.pump();
      expect(find.text(l.fullNameRequired), findsOneWidget);
      expect(find.text(l.phoneRequired), findsOneWidget);

      await tester.enterText(find.byKey(const Key('booking-name')), 'Ali');
      await tester.enterText(find.byKey(const Key('booking-phone')), '0770');
      await tester.ensureVisible(confirm);
      await tester.tap(confirm);
      await tester.pump();
      expect(find.text(l.fullNameRequired), findsNothing);
      expect(find.text(l.phoneInvalid), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('booking-phone')),
        '07701234567',
      );
      await tester.ensureVisible(confirm);
      await tester.tap(confirm);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(l.tmPagesBookPendingTitle), findsOneWidget);
      expect(find.textContaining('BK-1'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

class _FakeRepo implements ReservationRepository {
  @override
  Future<List<TimeSlot>> fetchAvailableSlots({
    required int branchId,
    required String date,
    int? serviceId,
  }) async => [
    for (final t in [
      '09:00',
      '09:30',
      '10:00',
      '10:30',
      '11:00',
      '11:30',
      '12:00',
      '12:30',
    ])
      TimeSlot(time: t, available: t != '09:30'),
  ];

  @override
  Future<BookingResult> createBooking({
    required int serviceId,
    required int branchId,
    required String scheduledAt,
    String? customerNotes,
    String? customerName,
    String? customerPhone,
    String? customerEmail,
    String? locale,
  }) async => BookingResult(
    id: 1,
    status: 'pending',
    scheduledAt: DateTime.parse(scheduledAt),
    branchName: 'Basra',
    serviceName: 'Tire installation',
    reference: 'BK-1',
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
