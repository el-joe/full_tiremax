import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../providers/favorites_provider.dart';

/// Web `/favorites` (`FavGrid`): the saved products as store cards — the
/// account's list when signed in, this device's list for guests.
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final ids = ref.watch(favoritesProvider);
    final async = ref.watch(favoriteProductsProvider);
    // a heart switched off drops its card at once, before the refetch
    final shown = [...?async.value?.where((p) => ids.contains(p.id))];

    return AppScaffold(
      title: l.favorites,
      body: async.isLoading && !async.hasValue
          ? const SkeletonList()
          : async.hasError && !async.hasValue
          ? ErrorState(onRetry: () => ref.invalidate(favoriteProductsProvider))
          : RefreshIndicator(
              onRefresh: () {
                ref.invalidate(favoritesProvider);
                return ref.refresh(favoriteProductsProvider.future);
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.gutter),
                children: [
                  if (shown.isEmpty)
                    TmPanel(
                      child: Column(
                        children: [
                          Text(
                            l.tmFavEmpty,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 16, height: 1.6),
                          ),
                          const SizedBox(height: 14),
                          TmButton(
                            label: l.tmFavBrowse,
                            expand: false,
                            onPressed: () => context.go('/store'),
                          ),
                        ],
                      ),
                    )
                  else
                    ProductGrid(products: shown),
                ],
              ),
            ),
    );
  }
}
