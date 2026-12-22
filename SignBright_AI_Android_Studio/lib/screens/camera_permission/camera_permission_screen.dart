// Builds the camera permission screen and connects its UI actions.

import 'package:flutter/material.dart';

import '../../widgets/app_button.dart';
import 'camera_permission_colors.dart';

class CameraPermissionScreen extends StatelessWidget {
  const CameraPermissionScreen({super.key, required this.onContinue});
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(leading: const BackButton()),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            const CircleAvatar(
              radius: 68,
              backgroundColor: CameraPermissionColors.iconBackground,
              child: Icon(Icons.photo_camera_outlined,
                color: CameraPermissionColors.cameraIcon, size: 72),
            ),
            const SizedBox(height: 24),
            const Text('Allow camera access\nto scan signs',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
            const Spacer(flex: 2),
            AppButton(label: 'Continue', onPressed: onContinue,
              backgroundColor: CameraPermissionColors.action),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => Navigator.pop(context), child: const Text('Back'),
            ),
          ],
        ),
      ),
    ),
  );
}
