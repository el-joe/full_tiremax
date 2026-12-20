import 'package:flutter_app/features/reservation/presentation/booking_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 19, 12);

  Map<String, String> check({
    bool isLogged = false,
    String name = 'Ali',
    String phone = '07701234567',
    String? date = '2026-12-20',
    String? time = '10:00',
  }) => validateBooking(
    isLogged: isLogged,
    name: name,
    phone: phone,
    date: date,
    time: time,
    now: now,
  );

  test('a complete guest booking in the future is valid', () {
    expect(check(), isEmpty);
    expect(check(phone: '+964 770 123 4567'), isEmpty);
  });

  test('guests need a name and an Iraqi mobile', () {
    expect(check(name: '  ').keys, ['name']);
    expect(check(phone: '').keys, ['phone']);
    expect(check(phone: '0770123').keys, ['phone']);
    expect(check(phone: '06701234567').keys, ['phone']);
  });

  test('signed-in customers are not asked for contact details', () {
    expect(check(isLogged: true, name: '', phone: ''), isEmpty);
  });

  test('the slot must exist and be in the future', () {
    expect(check(time: null).keys, ['date']);
    expect(check(date: '2026-12-19', time: '11:59').keys, ['date']);
    expect(check(date: '2026-12-19', time: '12:01'), isEmpty);
  });

  test('bookingDay pads and adds days', () {
    expect(bookingDay(0, now: DateTime(2026, 1, 5)), '2026-01-05');
    expect(bookingDay(1, now: DateTime(2026, 12, 31)), '2027-01-01');
  });
}
