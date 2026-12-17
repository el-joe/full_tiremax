import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/features/cart/models/customer_cart.dart';
import 'package:flutter_app/features/product/models/product.dart';

void main() {
  // Daftra products arrive without specs, warranty, year or country; one of
  // them used to take down the whole home and store screens.
  test('a product with null optional fields still parses', () {
    final p = Product.fromJson({
      'id': 1,
      'sku': '000135',
      'type': 'tire',
      'name': 'x',
      'short_description': null,
      'price': 25000,
      'effective_price': 25000,
      'has_discount': false,
      'is_flash_sale': false,
      'stock': 1,
      'in_stock': true,
      'manufacture_year': null,
      'manufacturer_warranty_months': null,
      'agency_warranty_months': null,
      'sales_count': 0,
      'views_count': 0,
      'is_featured': false,
      'tire_spec': null,
      'brand': {
        'id': 1,
        'slug': 'b',
        'name': 'b',
        'country': null,
        'is_active': true,
      },
    });
    expect(p.short_description, '');
    expect(p.manufacture_year, 0);
    expect(p.brand.country, '');
  });

  // used to make the whole cart fail to load
  test('a cart item on flash sale, with images, parses', () {
    final cart = CustomerCart.fromJson({
      'id': 1,
      'subtotal': 374000,
      'items_count': 4,
      'items': [
        {
          'id': 1,
          'product_id': 1,
          'quantity': 4,
          'unit_price': 93500,
          'total': 374000,
          'product': {
            'id': 1,
            'sku': 's',
            'type': 'tire',
            'name': 'x',
            'price': 110000,
            'effective_price': 93500,
            'has_discount': true,
            'is_flash_sale': true,
            'flash_sale': {'id': 7, 'title': 'F', 'discount_percent': 15},
            'stock': 1,
            'in_stock': true,
            'sales_count': 0,
            'views_count': 0,
            'is_featured': false,
            'images': [
              {'url': 'http://x/1.jpg', 'is_primary': true},
            ],
            'primary_image': 'http://x/1.jpg',
            'brand': {'id': 1, 'slug': 'b', 'name': 'b', 'is_active': true},
          },
        },
      ],
    });
    expect(cart.items.single.product.primary_image, 'http://x/1.jpg');
  });
}
