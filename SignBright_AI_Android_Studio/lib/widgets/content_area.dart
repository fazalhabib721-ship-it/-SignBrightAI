// Constrains and scrolls screen content on mobile and wider layouts.

import 'package:flutter/material.dart';

class ContentArea extends StatelessWidget {
  const ContentArea({
    super.key,
    required this.child,
  });
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [child],
          ),
        ),
      ),
    );
  }
}
