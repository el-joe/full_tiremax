import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../data/cart_repository.dart';
import '../providers/cart_provider.dart';
import 'cart_sheet.dart';

/// Cart tab: the web cart drawer content as a page. `showCartSheet` (in
/// `cart_sheet.dart`) shows the same content as a bottom sheet.
/// [restoreId] + [restoreToken] come from a WhatsApp cart-reminder link
/// (`/cart?restore=<id>&t=<token>`): the same items return on this device.
class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key, this.restoreId, this.restoreToken});

  final int? restoreId;
  final String? restoreToken;

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  @override
  void initState() {
    super.initState();
    final id = widget.restoreId, token = widget.restoreToken;
    if (id == null || token == null || token.isEmpty) return;
    final repo = ref.read(cartRepositoryProvider);
    final cart = ref.read(cartProvider.notifier);
    // best effort, as on the web: a stale link just shows the current cart
    repo
        .restoreCart(cartId: id, token: token)
        .then((_) => cart.refresh())
        .catchError((Object _) {});
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: context.l10n.tmCartTitle,
      body: RefreshIndicator(
        onRefresh: () => ref.read(cartProvider.notifier).refresh(),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.gutter),
          children: const [TmPanel(child: CartContent())],
        ),
      ),
    );
  }
}
