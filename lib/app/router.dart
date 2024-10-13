import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/home/home_screen.dart';
import '../features/not_found/not_found_screen.dart';
import '../features/order/order_screen.dart';
import '../features/signup/signup_screen.dart';
import '../features/survey/survey_screen.dart';
import 'site_scaffold.dart';

/// Page addresses. On the web these are the URLs people see and share.
abstract final class Routes {
  static const home = '/';
  static const order = '/order';
  static const signup = '/signup';
  static const survey = '/survey';
}

/// One entry per page in the header menu, in display order.
const navItems = [
  (label: 'Home', path: Routes.home),
  (label: 'Order now', path: Routes.order),
  (label: 'Join as delivery partner', path: Routes.signup),
  (label: 'Survey results', path: Routes.survey),
];

GoRouter createRouter({String initialLocation = Routes.home}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      ShellRoute(
        builder: (context, state, child) =>
            SiteScaffold(currentPath: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: Routes.home,
            builder: (context, state) =>
                const _Titled('Crave', child: HomeScreen()),
          ),
          GoRoute(
            path: Routes.order,
            builder: (context, state) =>
                const _Titled('Order - Crave', child: OrderScreen()),
          ),
          GoRoute(
            path: Routes.signup,
            builder: (context, state) =>
                const _Titled('Sign up - Crave', child: SignupScreen()),
          ),
          GoRoute(
            path: Routes.survey,
            builder: (context, state) =>
                const _Titled('Survey results - Crave', child: SurveyScreen()),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => const SiteScaffold(
      currentPath: null,
      child: _Titled('Page not found - Crave', child: NotFoundScreen()),
    ),
  );
}

/// Sets the browser tab title for one page.
class _Titled extends StatelessWidget {
  const _Titled(this.title, {required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Title(
      title: title,
      color: Theme.of(context).colorScheme.primary,
      child: child,
    );
  }
}
