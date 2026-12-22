// Shared button styling. Screens supply the label, icon and tap callback.

import 'package:flutter/material.dart';

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.outlined = false,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    if (outlined) {
      return OutlinedButton(
        style: OutlinedButton.styleFrom(foregroundColor: foregroundColor),
        onPressed: onPressed,
        child: Text(label),
      );
    }
    final style = FilledButton.styleFrom(
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
    );
    final buttonIcon = icon;
    if (buttonIcon != null) {
      return FilledButton.icon(
        style: style,
        onPressed: onPressed,
        icon: Icon(buttonIcon),
        label: Text(label),
      );
    }
    return FilledButton(style: style, onPressed: onPressed, child: Text(label));
  }
}
