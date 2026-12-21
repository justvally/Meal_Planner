import '../model/ingredient.dart';
import '../model/meal_plan.dart';
import '../model/meal_type.dart';
import '../model/planned_meal.dart';
import '../model/recipe.dart';

class MealPlanService {
  static const int minServings = 1;
  static const int maxServings = 20;

  final MealPlan mealPlan;

  MealPlanService({MealPlan? mealPlan}) : mealPlan = mealPlan ?? MealPlan();

  PlannedMeal planMeal({
    required DateTime date,
    required MealType slot,
    required Recipe recipe,
    required int servings,
    DateTime? today,
  }) {
    final now = today ?? DateTime.now();
    final todayDate = DateTime(now.year, now.month, now.day);
    final mealDate = DateTime(date.year, date.month, date.day);

    if (mealDate.isBefore(todayDate)) {
      throw ArgumentError('A meal cannot be planned for a day before today.');
    }
    if (servings < minServings || servings > maxServings) {
      throw ArgumentError(
          'Servings must be between $minServings and $maxServings.');
    }

    // A slot can hold several meals, so the new meal is added next to
    // any meal already planned there.
    final meal = PlannedMeal(
      date: mealDate,
      slot: slot,
      recipe: recipe,
      servings: servings,
    );
    mealPlan.meals.add(meal);
    return meal;
  }

  void removeMeal(PlannedMeal meal) {
    if (!mealPlan.meals.remove(meal)) {
      throw ArgumentError('This meal is not in the meal plan.');
    }
  }

  // The meals of the 7 days starting at weekStart, ordered by day, then
  // slot (breakfast, lunch, dinner), then the order they were planned.
  List<PlannedMeal> mealsForWeek(DateTime weekStart) {
    final result = <PlannedMeal>[];
    for (var i = 0; i < 7; i++) {
      // Built from parts rather than adding a Duration, so a daylight
      // saving change cannot shift the day.
      final day = DateTime(weekStart.year, weekStart.month, weekStart.day + i);
      for (final slot in MealType.values) {
        result.addAll(mealPlan.mealsAt(day, slot));
      }
    }
    return result;
  }

  // Ingredient amounts for the meal, scaled from the recipe's servings
  // to the planned servings (e.g. 300 g for 2 servings -> 450 g for 3).
  Map<Ingredient, double> requiredIngredients(PlannedMeal meal) {
    final factor = meal.servings / meal.recipe.servings;
    return meal.recipe.ingredients
        .map((ingredient, amount) => MapEntry(ingredient, amount * factor));
  }
}
