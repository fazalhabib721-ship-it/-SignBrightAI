// Displays the reference illustration and the primary Start scan action.

import 'package:flutter/material.dart';

import '../../../widgets/app_button.dart';
import '../home_colors.dart';

class HomeScanCard extends StatelessWidget {
  const HomeScanCard({super.key, required this.onStartScan});

  final VoidCallback onStartScan;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(21),
        child: Image.asset('assets/art/scan_art.webp', fit: BoxFit.cover),
      ),
      const SizedBox(height: 17),
      AppButton(
        onPressed: onStartScan,
        backgroundColor: HomeColors.heroStart,
        label: 'Start scan',
        icon: Icons.photo_camera_outlined,
      ),
    ],
  );
}
