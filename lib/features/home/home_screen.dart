import 'package:flutter/material.dart';

import '../../core/widgets/scroll_page.dart';
import 'widgets/about_section.dart';
import 'widgets/benefits_section.dart';
import 'widgets/faq_section.dart';
import 'widgets/features_section.dart';
import 'widgets/hero_section.dart';
import 'widgets/how_it_works_section.dart';
import 'widgets/join_section.dart';

/// Home page: the website's landing page, one section per widget.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ScrollPage(
      child: Column(
        children: [
          HeroSection(),
          AboutSection(),
          HowItWorksSection(),
          FeaturesSection(),
          BenefitsSection(),
          JoinSection(),
          FaqSection(),
        ],
      ),
    );
  }
}
