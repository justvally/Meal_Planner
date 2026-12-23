import 'ingredient.dart';
import 'meal_type.dart';

class Recipe {
  final String id;
  final bool isStarter;
  String name;
  MealType mealType;
  int servings;
  Map<Ingredient, double> ingredients;
  List<String> steps;

  Recipe({
    required this.id,
    required this.isStarter,
    required this.name,
    required this.mealType,
    required this.servings,
    required this.ingredients,
    required this.steps,
  });
}
