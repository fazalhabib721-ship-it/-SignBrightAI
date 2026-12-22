// Data definition or helper for scan guide.

import 'package:flutter/material.dart';

class ScanGuide extends StatelessWidget {
  const ScanGuide({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: BorderSide(color: colors.outlineVariant),
    );

    return ExpansionTile(
      shape: shape,
      collapsedShape: shape,
      backgroundColor: colors.surface,
      collapsedBackgroundColor: colors.surface,
      leading: const Icon(Icons.tips_and_updates_outlined),
      title: const Text(
        'Scan guide',
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: const Text('How to position your hands'),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        Text('1. Face the camera in good lighting.'),
        SizedBox(height: 6),
        Text('2. Keep both hands in frame when a sign uses both hands.'),
        SizedBox(height: 6),
        Text('3. Perform one supported sign at a time.'),
      ],
    );
  }
}
