// Data definition or helper for result language card.

import 'package:flutter/material.dart';

class ResultLanguageCard extends StatelessWidget {
  const ResultLanguageCard({
    super.key,
    required this.urdu,
    required this.onLanguageChanged,
  });

  final bool urdu;
  final ValueChanged<bool> onLanguageChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.translate, color: colors.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Result language',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: false, label: Text('English')),
                ButtonSegment(value: true, label: Text('اردو')),
              ],
              selected: {urdu},
              onSelectionChanged: (selection) {
                onLanguageChanged(selection.single);
              },
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 4,
                children: [
                  Text(
                    'Example output',
                    style: TextStyle(color: colors.onPrimaryContainer),
                  ),
                  Text(
                    urdu ? 'پانی' : 'Water',
                    textDirection: urdu ? TextDirection.rtl : TextDirection.ltr,
                    style: TextStyle(
                      color: colors.onPrimaryContainer,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
