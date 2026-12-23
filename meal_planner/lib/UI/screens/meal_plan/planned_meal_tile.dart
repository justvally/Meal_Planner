import 'package:flutter/material.dart';

import '../../../model/meal_status.dart';
import '../../../model/planned_meal.dart';
import '../../widgets/status_badge.dart';

class PlannedMealTile extends StatelessWidget {
  final PlannedMeal meal;
  final MealStatus status;
  final VoidCallback onTap;

  const PlannedMealTile({super.key, required this.meal, required this.status, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 4),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            children: [
              Expanded(child: Text(meal.recipe.name, style: const TextStyle(fontSize: 13))),
              StatusBadge(status: status),
            ],
          ),
        ),
      ),
    );
  }
}
