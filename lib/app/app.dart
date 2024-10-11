import 'package:flutter/material.dart';

import '../features/home/home_screen.dart';
import 'theme.dart';

class CraveApp extends StatelessWidget {
  const CraveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Crave',
      debugShowCheckedModeBanner: false,
      theme: craveTheme,
      home: const HomeScreen(),
    );
  }
}
