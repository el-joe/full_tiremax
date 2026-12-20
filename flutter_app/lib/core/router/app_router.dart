import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:go_router/go_router.dart';

import '../../features/articles/presentation/articles_screen.dart';
import '../../features/addresses/presentation/addresses_screen.dart';
import '../../features/auth/presentation/auth_sheet.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/cart/presentation/cart_screen.dart';
import '../../features/contact/presentation/contact_screen.dart';
import '../../features/orders/presentation/track_order_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/onboarding/presentation/splash_screen.dart';
import '../../features/compare/presentation/compare_screen.dart';
import '../../features/checkout/presentation/checkout_screen.dart';
import '../../features/favorites/presentation/favorites_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/store/data/store_repository.dart';
import '../../features/orders/presentation/order_detail_screen.dart';
import '../../features/orders/presentation/orders_screen.dart';
import '../../features/product/presentation/product_detail_screen.dart';
import '../../features/profile/presentation/about_screen.dart';
import '../../features/profile/presentation/legal_screens.dart';
import '../../features/profile/presentation/profile_home_screen.dart';
import '../../features/profile/presentation/profile_settings_screen.dart';
import '../../features/reservation/presentation/profile_reservation_detail_screen.dart';
import '../../features/reservation/presentation/profile_reservations_screen.dart';
import '../../features/orders/presentation/order_confirmation_screen.dart';
import '../../features/services/presentation/service_detail_screen.dart';
import '../../features/services/presentation/services_screen.dart';
import '../../features/store/presentation/store_screen.dart';
import '../../features/settings/presentation/whatsapp_fab.dart';
import '../../shared/widgets/bottom_nav_bar.dart';
import '../providers/device_state.dart';

/// Auth-gated paths, mirroring `middleware.ts`'s `PROTECTED_ROUTES`
/// (`["/profile/"]`): the account tab, favourites and notifications are open
/// to guests; only the account's sub-pages need a sign-in.
const List<String> protectedRoutes = ['/profile/'];

bool isProtectedPath(String path) => path.startsWith('/profile/');

/// Mirrors the first block of `middleware.ts`: guests opening
/// `/profile/(orders|bookings|reservation|reservations)[/ref]` land on
/// `/track-order?type=&reference=&phone=`. Returns null when not applicable.
String? guestTrackingRedirect(Uri uri) {
  final m = RegExp(
    r'^/profile/(orders|bookings|reservations|reservation)(?:/([A-Za-z0-9-]+))?/?$',
  ).firstMatch(uri.path);
  if (m == null) return null;
  final section = m.group(1)!;
  final ref = m.group(2);
  if (ref == null && section == 'orders') return null;
  final query = <String, String>{
    'type': section == 'orders' ? 'order' : 'booking',
    'reference': ?ref,
  };
  final phone = uri.queryParameters['phone'];
  if (phone != null && phone.isNotEmpty) query['phone'] = phone;
  return Uri(path: '/track-order', queryParameters: query).toString();
}

final routerRefreshProvider = ChangeNotifierProvider<_RouterRefreshNotifier>((
  ref,
) {
  final notifier = _RouterRefreshNotifier();
  ref.listen(authProvider, (previous, next) => notifier.refresh());
  return notifier;
});

class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

final goRouterProvider = Provider<GoRouter>((ref) {
  final refresh = ref.read(routerRefreshProvider);

  return GoRouter(
    initialLocation: splashPlayed ? '/' : '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final path = state.matchedLocation;
      final authState = ref.read(authProvider);
      final isLoggedIn = authState.value?.isLoggedIn ?? false;

      // Email links (`/profile/orders/{ref}?phone=`, `/profile/bookings[/ref]`)
      // send guests to the tracking page instead of the login sheet.
      if (!isLoggedIn) {
        final guestLink = guestTrackingRedirect(state.uri);
        if (guestLink != null) return guestLink;
      }

      if (!isLoggedIn && isProtectedPath(path)) {
        // Mirrors middleware.ts redirecting to `/?authDialog=on`.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final ctx = context;
          showAuthSheet(ctx);
        });
        return '/';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/',
            name: 'home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/store',
            name: 'store',
            builder: (context, state) {
              // Accepts a ProductFilters via `extra` (home hero search) or the
              // web's `?filter_products_type=` / `?filter_products_badge=`.
              final q = state.uri.queryParameters;
              final filters = state.extra is ProductFilters
                  ? state.extra as ProductFilters
                  : ProductFilters(
                      type: q['filter_products_type'],
                      badge: q['filter_products_badge'],
                      search: q['filter_products_search'],
                    );
              return StoreScreen(initialFilters: filters);
            },
          ),
          GoRoute(
            path: '/offers',
            name: 'offers',
            builder: (context, state) => const StoreScreen(
              isOffers: true,
              initialFilters: ProductFilters(badge: 'special_offer'),
            ),
          ),
          GoRoute(
            path: '/product/:id',
            name: 'product-detail',
            builder: (context, state) => ProductDetailScreen(
              productId: int.parse(state.pathParameters['id']!),
            ),
          ),
          GoRoute(
            path: '/compare',
            name: 'compare',
            builder: (context, state) => const CompareScreen(),
          ),
          GoRoute(
            path: '/services',
            name: 'services',
            // `?service_id=` opens the booking sheet for that service (web)
            builder: (context, state) => ServicesScreen(
              bookId: int.tryParse(
                state.uri.queryParameters['service_id'] ?? '',
              ),
            ),
          ),
          GoRoute(
            path: '/services/:slug',
            name: 'service-detail',
            builder: (context, state) =>
                ServiceDetailScreen(slug: state.pathParameters['slug']!),
          ),
          // Booking moved into a sheet on /services (web redirect).
          GoRoute(
            path: '/reservation',
            name: 'reservation',
            redirect: (context, state) {
              final id = state.uri.queryParameters['service_id'];
              return id == null ? '/services' : '/services?service_id=$id';
            },
          ),
          GoRoute(
            path: '/cart',
            name: 'cart',
            // reminder link: /cart?restore=<id>&t=<token>
            builder: (context, state) => CartScreen(
              restoreId: int.tryParse(
                state.uri.queryParameters['restore'] ?? '',
              ),
              restoreToken: state.uri.queryParameters['t'],
            ),
          ),
          GoRoute(
            path: '/checkout',
            name: 'checkout',
            builder: (context, state) => const CheckoutScreen(),
          ),
          GoRoute(
            path: '/order-confirmation/:id',
            name: 'order-confirmation',
            builder: (context, state) => OrderConfirmationScreen(
              orderId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
            ),
          ),
          GoRoute(
            path: '/favorites',
            name: 'favorites',
            builder: (context, state) => const FavoritesScreen(),
          ),
          GoRoute(
            path: '/notifications',
            name: 'notifications',
            builder: (context, state) => const NotificationsScreen(),
          ),
          GoRoute(
            path: '/profile',
            name: 'profile',
            builder: (context, state) => const ProfileHomeScreen(),
          ),
          GoRoute(
            path: '/profile/settings',
            name: 'profile-settings',
            builder: (context, state) => const ProfileSettingsScreen(),
          ),
          GoRoute(
            path: '/profile/addresses',
            name: 'profile-addresses',
            builder: (context, state) => const AddressesScreen(),
          ),
          GoRoute(
            path: '/profile/orders',
            name: 'profile-orders',
            builder: (context, state) => const OrdersScreen(),
          ),
          GoRoute(
            path: '/profile/orders/:id',
            name: 'profile-order-detail',
            builder: (context, state) => OrderDetailScreen(
              orderId: int.parse(state.pathParameters['id']!),
            ),
          ),
          GoRoute(
            path: '/profile/reservations',
            name: 'profile-reservations',
            builder: (context, state) => const ProfileReservationsScreen(),
          ),
          GoRoute(
            path: '/profile/reservations/:id',
            name: 'profile-reservation-detail',
            builder: (context, state) => ProfileReservationDetailScreen(
              reservationId: int.parse(state.pathParameters['id']!),
            ),
          ),
          GoRoute(
            path: '/contact',
            name: 'contact',
            builder: (context, state) => const ContactScreen(),
          ),
          GoRoute(
            path: '/track-order',
            name: 'track-order',
            builder: (context, state) => TrackOrderScreen(
              reference: state.uri.queryParameters['reference'],
              phone: state.uri.queryParameters['phone'],
              type: state.uri.queryParameters['type'],
            ),
          ),
          GoRoute(
            path: '/articles',
            name: 'articles',
            builder: (context, state) => const ArticlesScreen(),
          ),
          GoRoute(
            path: '/articles/:slug',
            name: 'article',
            builder: (context, state) =>
                ArticleDetailScreen(slug: state.pathParameters['slug']!),
          ),
          GoRoute(
            path: '/about',
            name: 'about',
            builder: (context, state) => const AboutScreen(),
          ),
          GoRoute(
            path: '/privacy-policy',
            name: 'privacy-policy',
            builder: (context, state) => const PrivacyPolicyScreen(),
          ),
          GoRoute(
            path: '/terms',
            name: 'terms',
            builder: (context, state) => const TermsAndConditionsScreen(),
          ),
        ],
      ),
    ],
  );
});

/// Shell of every screen after onboarding: the page, the floating WhatsApp
/// help button and (outside product / checkout / booking flows) the tab bar.
class AppShell extends ConsumerWidget {
  const AppShell({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(couponSyncProvider);
    final path = GoRouterState.of(context).uri.path;
    final tabs = BottomNavBar.showsOn(path);
    return Scaffold(
      body: Stack(
        children: [
          child,
          // web `#waFloat`: physical bottom-left; flows have their own bars
          if (tabs && path != '/cart')
            const Positioned(left: 10, bottom: 14, child: WhatsappFab()),
        ],
      ),
      bottomNavigationBar: tabs ? const BottomNavBar() : null,
    );
  }
}
