/// Money rules of the one-page checkout (web `Checkout.tsx`, backend
/// `OrderService`): shipping and fitting are never charged together.
library;

/// Branch fitting: per-tyre fee, free for a set of 4 or more.
num fittingFee({
  required bool branch,
  required int tyres,
  required num feePerTyre,
}) => branch && tyres > 0 && tyres < 4 ? tyres * feePerTyre : 0;

/// [discount] is the figure `cart/apply-offer` returned (the API already
/// limits a coupon to tyres and batteries); [shipping] is null until a
/// governorate is picked and ignored at the branch.
num checkoutTotal({
  required num subtotal,
  num discount = 0,
  num? shipping,
  required bool branch,
  required int tyres,
  required num feePerTyre,
  num extra = 0,
}) {
  final goods = subtotal - discount;
  return (goods < 0 ? 0 : goods) +
      (branch ? 0 : shipping ?? 0) +
      extra +
      fittingFee(branch: branch, tyres: tyres, feePerTyre: feePerTyre);
}

/// Branch slots are Baghdad wall-clock times (web `baghdad()`).
String baghdadIso(String day, String time) => '${day}T$time:00+03:00';

/// "2026-12-20 10:00" on the Baghdad clock (UTC+3, no DST).
String baghdadText(String iso) {
  final d = DateTime.parse(iso).toUtc().add(const Duration(hours: 3));
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${two(d.month)}-${two(d.day)} ${two(d.hour)}:${two(d.minute)}';
}

/// `yyyy-MM-dd` of [n] days from [from].
String dayFrom(DateTime from, int n) {
  final d = DateTime(from.year, from.month, from.day + n);
  return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

/// Field -> error code of the customer part (web `createOrderSchema`).
Map<String, String> checkoutErrors({
  required String name,
  required String phone,
  required bool branch,
  int? branchId,
  int? governorateId,
  String address = '',
  String? time,
  required bool Function(String) validPhone,
}) {
  final e = <String, String>{};
  if (name.trim().isEmpty || name.trim().length > 120) e['name'] = 'required';
  if (phone.trim().isEmpty) {
    e['phone'] = 'required';
  } else if (phone.trim().length > 20 || !validPhone(phone.trim())) {
    e['phone'] = 'phone';
  }
  if (branch) {
    if (branchId == null) e['branch'] = 'required';
    if (time == null) e['time'] = 'slots';
  } else {
    if (governorateId == null) e['governorate'] = 'required';
    final a = address.trim();
    if (a.isEmpty) {
      e['address'] = 'required';
    } else if (a.length <= 12 || a.length > 255) {
      e['address'] = 'address';
    }
  }
  return e;
}
