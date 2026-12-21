import 'meal_type.dart';
import 'planned_meal.dart';

class MealPlan {
  final List<PlannedMeal> meals;

  MealPlan({List<PlannedMeal>? meals}) : meals = meals ?? [];

  // A slot can hold any number of meals; they are returned in the order
  // they were planned.
  List<PlannedMeal> mealsAt(DateTime date, MealType slot) {
    return meals
        .where((meal) =>
            meal.slot == slot &&
            meal.date.year == date.year &&
            meal.date.month == date.month &&
            meal.date.day == date.day)
        .toList();
  }

  @override
  String toString() => 'MealPlan(${meals.length} meals)';
}
