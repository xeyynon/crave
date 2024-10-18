import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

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

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Crave',
      debugShowCheckedModeBanner: false,
      theme: craveTheme,
      routerConfig: _router,
    );
  }
}
