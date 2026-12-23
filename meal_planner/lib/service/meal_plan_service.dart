import '../model/ingredient.dart';
import '../model/meal_plan.dart';
import '../model/meal_type.dart';
import '../model/planned_meal.dart';
import '../model/recipe.dart';

class MealPlanService {
  static const int minServings = 1;
  static const int maxServings = 20;

  final MealPlan mealPlan = MealPlan();
  int _nextId = 1;

  DateTime onlyDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  PlannedMeal planMeal({
    required DateTime date,
    required MealType slot,
    required Recipe recipe,
    required int servings,
    DateTime? today,
  }) {
    DateTime now = today != null ? today : DateTime.now();
    DateTime mealDay = onlyDay(date);

    if (mealDay.isBefore(onlyDay(now))) {
      throw ArgumentError('A meal cannot be planned for a day before today.');
    }
    if (servings < minServings || servings > maxServings) {
      throw ArgumentError('Servings must be between $minServings and $maxServings.');
    }

    PlannedMeal meal = PlannedMeal(id: 'meal$_nextId', date: mealDay, slot: slot, recipe: recipe, servings: servings);
    _nextId++;
    mealPlan.meals.add(meal);
    return meal;
  }

  void removeMeal(PlannedMeal meal) {
    if (!mealPlan.meals.contains(meal)) {
      throw ArgumentError('This meal is not in the meal plan.');
    }
    mealPlan.meals.remove(meal);
  }

  List<PlannedMeal> mealsAt(DateTime date, MealType slot) {
    List<PlannedMeal> result = [];
    for (PlannedMeal meal in mealPlan.meals) {
      if (meal.slot == slot && onlyDay(meal.date) == onlyDay(date)) {
        result.add(meal);
      }
    }
    return result;
  }

  List<PlannedMeal> mealsForWeek(DateTime weekStart) {
    List<PlannedMeal> result = [];
    for (int i = 0; i < 7; i++) {
      DateTime day = DateTime(weekStart.year, weekStart.month, weekStart.day + i);
      for (MealType slot in MealType.values) {
        result.addAll(mealsAt(day, slot));
      }
    }
    return result;
  }

  Map<Ingredient, double> requiredIngredients(PlannedMeal meal) {
    Map<Ingredient, double> result = {};
    for (Ingredient ingredient in meal.recipe.ingredients.keys) {
      double recipeAmount = meal.recipe.ingredients[ingredient]!;
      result[ingredient] = recipeAmount * meal.servings / meal.recipe.servings;
    }
    return result;
  }
}
