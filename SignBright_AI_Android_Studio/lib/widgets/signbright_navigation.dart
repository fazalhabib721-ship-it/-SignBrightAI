// Shared bottom navigation for Home, Scan, Library and History.

import 'package:flutter/material.dart';

import '../constant/app_color/app_color.dart';

class SignBrightNavigation extends StatelessWidget {
  const SignBrightNavigation({super.key, required this.selected, required this.onSelect});
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      height: 69,
      backgroundColor: mint,
      indicatorColor: const Color(0xFFCDEDE0),
      selectedIndex: selected,
      onDestinationSelected: onSelect,
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
        NavigationDestination(icon: Icon(Icons.photo_camera_outlined), label: 'Scan'),
        NavigationDestination(icon: Icon(Icons.menu_book_outlined), label: 'Library'),
        NavigationDestination(icon: Icon(Icons.history), label: 'History'),
      ],
    );
  }
}
