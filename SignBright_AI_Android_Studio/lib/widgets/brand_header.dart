// Shared SignBright name and icon used by the primary screens.

import 'package:flutter/material.dart';

import '../constant/app_color/app_color.dart';

class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key, this.large = false});
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: large ? MainAxisAlignment.center : MainAxisAlignment.start,
      children: [
        Icon(Icons.back_hand_outlined, color: green, size: large ? 42 : 32),
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('SignBright AI', style: TextStyle(
                fontSize: large ? 31 : 22, fontWeight: FontWeight.w800,
              )),
              if (!large) const Text('Pakistani Sign Language'),
            ],
          ),
        ),
      ],
    );
  }
}
