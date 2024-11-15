import 'package:flutter/material.dart';

import 'home_section.dart';

/// Questions and answers. Opening one closes the others.
class FaqSection extends StatefulWidget {
  const FaqSection({super.key});

  static const faqs = [
    (
      question: 'How much does delivery cost?',
      answer: 'Crave offers transparent, low fees designed for students.',
    ),
    (
      question: 'Who can order and deliver food?',
      answer: 'All students on campus can place orders and become delivery partners.',
    ),
    (
      question: 'Is my information safe with Crave?',
      answer: 'Your details stay in this browser. Nothing is sent to a server.',
    ),
  ];

  @override
  State<FaqSection> createState() => _FaqSectionState();
}

class _FaqSectionState extends State<FaqSection> {
  int? _open;

  @override
  Widget build(BuildContext context) {
    return HomeSection(
      title: 'FAQs',
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Column(
          children: [
            for (var i = 0; i < FaqSection.faqs.length; i++)
              _FaqItem(
                key: ValueKey('faq-$i'),
                question: FaqSection.faqs[i].question,
                answer: FaqSection.faqs[i].answer,
                open: _open == i,
                onToggle: () => setState(() => _open = _open == i ? null : i),
              ),
          ],
        ),
      ),
    );
  }
}

class _FaqItem extends StatelessWidget {
  const _FaqItem({
    super.key,
    required this.question,
    required this.answer,
    required this.open,
    required this.onToggle,
  });

  final String question;
  final String answer;
  final bool open;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Column(
      children: [
        Semantics(
          expanded: open,
          child: ListTile(
            onTap: onToggle,
            title: Text(
              question,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            trailing: Icon(open ? Icons.expand_less : Icons.expand_more),
          ),
        ),
        AnimatedSize(
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 200),
          alignment: Alignment.topCenter,
          child: open
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(answer, style: textTheme.bodyLarge),
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
