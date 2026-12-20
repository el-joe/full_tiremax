import 'package:flutter_app/shared/sheets/whatsapp_help_sheet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('popping a page restores the previous page sentence', () {
    final c = ProviderContainer();
    final lead = c.read(waLeadProvider.notifier);
    final services = Object(), product = Object();
    lead.put(services, 'services');
    lead.put(product, 'product', 'body');
    expect(c.read(waLeadProvider), (text: 'product', body: 'body'));
    lead.put(product, 'product x2'); // same page updates in place
    lead.clear(product);
    expect(c.read(waLeadProvider)?.text, 'services');
    lead.clear(services);
    expect(c.read(waLeadProvider), isNull);
    c.dispose();
    lead.clear(services); // after the scope is gone: no throw
  });
}
