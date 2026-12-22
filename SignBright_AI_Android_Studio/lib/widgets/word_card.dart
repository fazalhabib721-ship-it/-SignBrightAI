// Shows the bilingual label with the selected language emphasized.

import 'package:flutter/material.dart';
import '../models/sign.dart';

class WordCard extends StatelessWidget {
  const WordCard({
    super.key,
    required this.sign,
    required this.urdu,
    required this.backgroundColor,
    required this.iconColor,
  });

  final Color backgroundColor;
  final Color iconColor;

  final Sign sign;
  final bool urdu;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: backgroundColor,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            DecoratedBox(
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Icon(sign.icon, color: iconColor, size: 28),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              urdu ? sign.urdu : sign.english,
              textDirection: urdu ? TextDirection.rtl : TextDirection.ltr,
              style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
            ),
            Text(
              urdu ? sign.english : sign.urdu,
              textDirection: urdu ? TextDirection.ltr : TextDirection.rtl,
              style: const TextStyle(fontSize: 22, color: Color(0xFF51665E)),
            ),
          ],
        ),
      ),
    );
  }
}
