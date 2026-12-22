// Reports the English or Urdu choice to the parent screen.

import 'package:flutter/material.dart';

import '../constant/app_color/app_color.dart';

class LanguageToggle extends StatelessWidget {
  const LanguageToggle({super.key, required this.urdu, required this.onChange});
  final bool urdu;
  final ValueChanged<bool> onChange;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 270),
        child: DecoratedBox(
          decoration: BoxDecoration(color: mint, borderRadius: BorderRadius.circular(42)),
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: Row(
              children: [false, true].map((value) => Expanded(
                child: TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: urdu == value ? green : null,
                    foregroundColor: urdu == value ? Colors.white : ink,
                    minimumSize: const Size(0, 43),
                  ),
                  onPressed: () => onChange(value),
                  child: Text(value ? 'اردو' : 'English'),
                ),
              )).toList(),
            ),
          ),
        ),
      ),
    );
  }
}
