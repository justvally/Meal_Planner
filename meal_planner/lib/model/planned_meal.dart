import 'meal_type.dart';
import 'recipe.dart';

class PlannedMeal {
  final String id;
  final DateTime date;
  final MealType slot;
  final Recipe recipe;
  final int servings;
  bool isCooked;

  PlannedMeal({
    required this.id,
    required this.date,
    required this.slot,
    required this.recipe,
    required this.servings,
    this.isCooked = false,
  });
}
