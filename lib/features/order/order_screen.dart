import 'package:flutter/material.dart';

import '../../core/widgets/page_in_progress.dart';

class OrderScreen extends StatelessWidget {
  const OrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PageInProgress(
      title: 'Place your order',
      note: 'Ordering is being built. It is not available yet.',
    );
  }
}
