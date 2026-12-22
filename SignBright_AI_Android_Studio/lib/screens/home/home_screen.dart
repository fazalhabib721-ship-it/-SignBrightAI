// Builds the home screen and connects its UI actions.

import 'package:flutter/material.dart';

import '../../widgets/brand_header.dart';
import '../../widgets/language_toggle.dart';
import 'widgets/home_scan_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.urdu,
    required this.onStartScan,
    required this.onLanguageChanged,
    required this.onLibrary,
    required this.onPractice,
  });

  final bool urdu;
  final VoidCallback onStartScan;
  final ValueChanged<bool> onLanguageChanged;
  final VoidCallback onLibrary;
  final VoidCallback onPractice;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const BrandHeader(large: true),
      const SizedBox(height: 13),
      const Text('Recognize PSL signs', textAlign: TextAlign.center,
        style: TextStyle(fontSize: 25, fontWeight: FontWeight.w700)),
      const SizedBox(height: 19),
      HomeScanCard(onStartScan: onStartScan),
      const SizedBox(height: 16),
      LanguageToggle(urdu: urdu, onChange: onLanguageChanged),
      const SizedBox(height: 16),
      OutlinedButton.icon(
        onPressed: onLibrary, icon: const Icon(Icons.menu_book_outlined),
        label: const Text('Sign Library'),
      ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: onPractice, icon: const Icon(Icons.play_arrow_outlined),
        label: const Text('Practice'),
      ),
    ],
  );
}
