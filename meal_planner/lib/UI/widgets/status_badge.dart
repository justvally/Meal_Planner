import 'package:flutter/material.dart';

import '../../model/meal_status.dart';
import '../app_theme.dart';

class StatusBadge extends StatelessWidget {
  final MealStatus status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    String text;
    Color color;
    switch (status) {
      case MealStatus.cooked:
        text = 'Cooked';
        color = AppTheme.labelGrey;
        break;
      case MealStatus.ready:
        text = 'Ready';
        color = AppTheme.primary;
        break;
      case MealStatus.missing:
        text = 'Missing';
        color = AppTheme.missing;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }
}
