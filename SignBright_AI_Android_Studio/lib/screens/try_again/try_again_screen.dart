// Builds the try again screen and connects its UI actions.

import 'package:flutter/material.dart';

import 'try_again_colors.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_screen.dart';
import '../../widgets/scan_preview.dart';

class TryAgainScreen extends StatelessWidget {
  const TryAgainScreen({
    super.key,
    required this.onTryAgain,
    required this.onStop,
  });

  final VoidCallback onTryAgain;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    return Screen(
      title: 'Try again',
      children: [
        const ScanPreview(backgroundColor: TryAgainColors.preview, frameColor: TryAgainColors.frame),
        const SizedBox(height: 16),
        const Text('Sign not recognized',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const Text('Keep your hands inside the frame.'),
        const SizedBox(height: 12),
        AppButton(
          backgroundColor: TryAgainColors.action,
          onPressed: onTryAgain,
          label: 'Try again',
        ),
        TextButton(onPressed: onStop, child: const Text('Stop scan')),
      ],
    );
  }
}
