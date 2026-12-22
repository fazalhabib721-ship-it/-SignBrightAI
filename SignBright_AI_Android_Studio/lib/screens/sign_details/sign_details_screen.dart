// Builds the sign details screen and connects its UI actions.

import 'package:flutter/material.dart';

import '../../models/sign.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_screen.dart';
import 'sign_details_colors.dart';

class SignDetailsScreen extends StatelessWidget {
  const SignDetailsScreen({
    super.key, required this.sign, required this.urdu, required this.onPreview,
  });

  final Sign sign;
  final bool urdu;
  final VoidCallback onPreview;

  @override
  Widget build(BuildContext context) => Screen(
    title: 'Back',
    children: [
      Text('${sign.english} / ${sign.urdu}',
        style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800)),
      const SizedBox(height: 24),
      ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Verified demonstration clip pending.')),
          ),
          child: Image.asset('assets/art/demo_art.webp'),
        ),
      ),
      const SizedBox(height: 22),
      const Text('PSL demonstration',
        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
      const Text('Watch the sign in Pakistani Sign Language (PSL) and then practice it yourself.'),
      const SizedBox(height: 28),
      AppButton(label: 'Practice sign', icon: Icons.play_arrow,
        backgroundColor: SignDetailsColors.action,
        onPressed: () => Navigator.pop(context, 'practice')),
      TextButton(onPressed: onPreview, child: const Text('Preview sample result')),
    ],
  );
}
