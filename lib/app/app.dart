import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/sample_menu.dart';
import '../features/order/order_controller.dart';
import '../features/order/order_scope.dart';
import 'router.dart';
import 'theme.dart';

class CraveApp extends StatefulWidget {
  const CraveApp({super.key, this.initialLocation = Routes.home});

  /// The page to open first. The browser address decides this on the web;
  /// tests set it directly.
  final String initialLocation;

  @override
  State<CraveApp> createState() => _CraveAppState();
}

class _CraveAppState extends State<CraveApp> {
  late final GoRouter _router = createRouter(
    initialLocation: widget.initialLocation,
  );

  /// The one in-progress order, kept while moving between pages.
  final _order = OrderController(menu: sampleMenu);

  @override
  void dispose() {
    _router.dispose();
    _order.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return OrderScope(
      order: _order,
      child: MaterialApp.router(
        title: 'Crave',
        debugShowCheckedModeBanner: false,
        theme: craveTheme,
        routerConfig: _router,
      ),
    );
  }
}
