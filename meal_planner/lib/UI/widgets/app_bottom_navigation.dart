import 'package:flutter/material.dart';

import '../app_theme.dart';

class AppBottomNavigation extends StatelessWidget {
  final int currentIndex;
  final void Function(int index) onTap;

  const AppBottomNavigation({super.key, required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    const Color on = AppTheme.primary;
    const Color off = AppTheme.labelGrey;

    return Container(
      decoration: BoxDecoration(border: Border(top: BorderSide(color: AppTheme.line))),
      child: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: onTap,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.kitchen_outlined, color: off),
            selectedIcon: Icon(Icons.kitchen, color: on),
            label: 'Pantry',
            tooltip: 'Pantry',
          ),
          NavigationDestination(
            icon: const Icon(Icons.menu_book_outlined, color: off),
            selectedIcon: Icon(Icons.menu_book, color: on),
            label: 'Recipes',
            tooltip: 'Recipes',
          ),
          NavigationDestination(
            icon: const Icon(Icons.calendar_month_outlined, color: off),
            selectedIcon: Icon(Icons.calendar_month, color: on),
            label: 'Meal Plan',
            tooltip: 'Meal Plan',
          ),
        ],
      ),
    );
  }
}
