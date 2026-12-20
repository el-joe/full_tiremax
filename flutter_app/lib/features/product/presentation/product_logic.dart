import '../../../shared/widgets/widgets.dart' show canBuy;
import '../../settings/data/public_settings_repository.dart';
import '../models/product.dart';

/// Quantity buttons of the product page (web: 1 / 2 / 4, capped by stock).
List<int> qtyOptions(int stock) => [1, 2, 4].where((n) => n <= stock).toList();

/// Which fitting line a tyre shows under the quantity (web `#fitCost`).
enum FitLine { included, free, left }

FitLine fitLine(int qty, int stock) =>
    qty == 4 ? FitLine.included : (stock >= 4 ? FitLine.free : FitLine.left);

/// The pressure-gauge add-on is offered with buyable tyres while it is in
/// stock (web `addon`).
AddonProduct? addonFor(Product p, AddonProduct? a) =>
    p.type == 'tire' && canBuy(p) && a != null && a.stock > 0 && a.id != p.id
    ? a
    : null;

/// "إجمالي الاختيار": quantity × unit price (+ the add-on when ticked).
num selectionTotal(Product p, int qty, {AddonProduct? addon}) =>
    qty * p.effective_price + (addon?.price ?? 0);

int warrantyMonths(Product p) =>
    p.agency_warranty_months + p.manufacturer_warranty_months;

/// Load index + speed rating ("91V"), or the battery's cold-crank current.
String productRating(Product p) => p.battery_spec != null
    ? '${p.battery_spec!.cca}A'
    : '${p.tire_spec?.load_index ?? ''}${p.tire_spec?.speed_rating ?? ''}';

/// Size shown on the page: "12V · 70Ah" for batteries, else the tyre size.
String pageSize(Product p) => p.battery_spec != null
    ? '${p.battery_spec!.voltage}V · ${p.battery_spec!.ampere_hour}Ah'
    : (p.tire_spec?.size_string ?? '');

/// Descriptions arrive as one block with inline "▪/•" bullets: the first
/// chunk is the intro, the rest are bullets (web `splitDescription`).
({String intro, List<String> bullets}) splitDescription(String raw) {
  final parts = raw
      .replaceAll(RegExp(r'<[^>]+>'), ' ')
      .replaceAll('\r', '')
      .split(RegExp(r'\n+|\s*[▪•●■◾]\s*'))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  return (
    intro: parts.isEmpty ? '' : parts.first,
    bullets: parts.skip(1).toList(),
  );
}
