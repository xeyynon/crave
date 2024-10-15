import 'package:flutter/material.dart';

import 'widgets/about_section.dart';
import 'widgets/hero_section.dart';

/// Home page: the website's landing page, one section per widget.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      child: Column(
        children: [
          HeroSection(),
          AboutSection(),
        ],
      ),
    );
  }
}
