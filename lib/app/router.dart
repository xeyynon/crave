import 'package:go_router/go_router.dart';

import '../features/home/home_screen.dart';
import '../features/not_found/not_found_screen.dart';
import '../features/order/history_screen.dart';
import '../features/order/order_screen.dart';
import '../features/order/placed_screen.dart';
import '../features/order/review_screen.dart';
import '../features/signup/signup_screen.dart';
import '../features/survey/survey_screen.dart';
import 'site_scaffold.dart';

/// Page addresses. On the web these are the URLs people see and share.
abstract final class Routes {
  static const home = '/';
  static const order = '/order';
  static const orderReview = '/order/review';
  static const orderPlaced = '/order/placed';
  static const orders = '/orders';
  static const signup = '/signup';
  static const survey = '/survey';
}

/// Whether the header link for [linkPath] belongs to the page at
/// [currentPath]: "Order now" stays marked on /order/review too.
bool isCurrentSection(String linkPath, String? currentPath) {
  if (currentPath == null) return false;
  if (linkPath == Routes.home) return currentPath == Routes.home;
  return currentPath == linkPath || currentPath.startsWith('$linkPath/');
}

/// One entry per page in the header menu, in display order.
const navItems = [
  (label: 'Home', path: Routes.home),
  (label: 'Order now', path: Routes.order),
  (label: 'Join as delivery partner', path: Routes.signup),
  (label: 'Survey results', path: Routes.survey),
  (label: 'My orders', path: Routes.orders),
];

/// The browser tab title for a page address (null = no such page). Set by
/// the shared header on every navigation, so going back to a page that was
/// already open underneath still updates the tab.
String pageTitle(String? path) {
  const notFound = 'Page not found - Crave';
  if (path == null) return notFound;
  final known = switch (path) {
    Routes.home => 'Crave',
    Routes.order => 'Order - Crave',
    Routes.orderReview => 'Review order - Crave',
    Routes.orderPlaced => 'Order placed - Crave',
    Routes.orders => 'My orders - Crave',
    Routes.signup => 'Sign up - Crave',
    Routes.survey => 'Survey results - Crave',
    _ => null,
  };
  if (known != null) return known;
  final prefix = '${Routes.orders}/';
  if (path.startsWith(prefix) && path.length > prefix.length) {
    return '${path.substring(prefix.length)} - Crave';
  }
  return notFound;
}

GoRouter createRouter({String initialLocation = Routes.home}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      ShellRoute(
        builder: (context, state, child) =>
            SiteScaffold(currentPath: state.uri.path, child: child),
        // Every page is a top-level route, never a child of another page.
        // With child routes, browser Back popped the child but go_router kept
        // it as "current", so browser Forward to it changed the address and
        // not the page (seen in Chrome, 2026-12-08).
        routes: [
          GoRoute(
            path: Routes.home,
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: Routes.order,
            builder: (context, state) => const OrderScreen(),
          ),
          GoRoute(
            path: Routes.orderReview,
            builder: (context, state) => const ReviewScreen(),
          ),
          GoRoute(
            path: Routes.orderPlaced,
            builder: (context, state) => const PlacedScreen(),
          ),
          GoRoute(
            path: Routes.orders,
            builder: (context, state) => const HistoryScreen(),
          ),
          GoRoute(
            path: '${Routes.orders}/:reference',
            builder: (context, state) =>
                PlacedScreen(reference: state.pathParameters['reference']!),
          ),
          GoRoute(
            path: Routes.signup,
            builder: (context, state) => const SignupScreen(),
          ),
          GoRoute(
            path: Routes.survey,
            builder: (context, state) => const SurveyScreen(),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) =>
        const SiteScaffold(currentPath: null, child: NotFoundScreen()),
  );
}
