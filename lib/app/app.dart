import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/storage/local_store.dart';
import '../data/sample_menu.dart';
import '../features/order/order_controller.dart';
import '../features/order/order_scope.dart';
import '../features/signup/profile.dart';
import 'router.dart';
import 'theme.dart';

class CraveApp extends StatefulWidget {
  const CraveApp({super.key, this.initialLocation = Routes.home, this.store});

  /// The page to open first. The browser address decides this on the web;
  /// tests set it directly.
  final String initialLocation;

  /// Where orders and sign-up details are kept between visits. Without one
  /// nothing is saved (most tests).
  final LocalStore? store;

  @override
  State<CraveApp> createState() => _CraveAppState();
}

class _CraveAppState extends State<CraveApp> {
  late final GoRouter _router = createRouter(
    initialLocation: widget.initialLocation,
  );

  /// The one in-progress order, kept while moving between pages.
  late final _order = OrderController(menu: sampleMenu, store: widget.store);

  /// Saved sign-up details, if any.
  late final _profile = ProfileController(store: widget.store);

  @override
  void dispose() {
    _router.dispose();
    _order.dispose();
    _profile.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return OrderScope(
      order: _order,
      child: ProfileScope(
        profile: _profile,
        child: MaterialApp.router(
          title: 'Crave',
          debugShowCheckedModeBanner: false,
          theme: craveTheme,
          routerConfig: _router,
        ),
      ),
    );
  }
}
