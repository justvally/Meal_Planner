import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/model/ingredient.dart';
import 'package:meal_planner/model/meal_type.dart';
import 'package:meal_planner/model/recipe.dart';
import 'package:meal_planner/model/unit.dart';
import 'package:meal_planner/service/meal_plan_service.dart';

void main() {
  final rice = Ingredient(id: 'ing1', name: 'Rice', unit: Unit.g);
  final egg = Ingredient(id: 'ing2', name: 'Egg', unit: Unit.pcs);
  final today = DateTime(2026, 11, 20);

  late MealPlanService service;
  late Recipe friedRice;

  setUp(() {
    service = MealPlanService();
    friedRice = Recipe(
      name: 'Fried rice',
      mealType: MealType.dinner,
      servings: 2,
      ingredients: {rice: 300, egg: 2},
    );
  });

  group('planMeal', () {
    test('plans a meal for tomorrow', () {
      final tomorrow = today.add(const Duration(days: 1));

      final meal = service.planMeal(
        date: tomorrow,
        slot: MealType.dinner,
        recipe: friedRice,
        servings: 2,
        today: today,
      );

      expect(service.mealPlan.meals, [meal]);
      expect(service.mealPlan.mealAt(tomorrow, MealType.dinner), meal);
      expect(meal.isCooked, isFalse);
    });

    test('rejects a meal planned for yesterday', () {
      expect(
        () => service.planMeal(
          date: today.subtract(const Duration(days: 1)),
          slot: MealType.dinner,
          recipe: friedRice,
          servings: 2,
          today: today,
        ),
        throwsArgumentError,
      );
      expect(service.mealPlan.meals, isEmpty);
    });

    test('accepts a meal planned for today (boundary)', () {
      final meal = service.planMeal(
        date: DateTime(2026, 11, 20, 23, 59),
        slot: MealType.lunch,
        recipe: friedRice,
        servings: 1,
        today: DateTime(2026, 11, 20, 8),
      );

      expect(meal.date, today);
    });

    test('rejects 0 servings', () {
      expect(
        () => service.planMeal(
          date: today,
          slot: MealType.dinner,
          recipe: friedRice,
          servings: 0,
          today: today,
        ),
        throwsArgumentError,
      );
    });

    test('replaces the meal in a slot that is already filled', () {
      final omelette = Recipe(
        name: 'Omelette',
        mealType: MealType.dinner,
        servings: 1,
        ingredients: {egg: 2},
      );
      service.planMeal(
        date: today,
        slot: MealType.dinner,
        recipe: friedRice,
        servings: 2,
        today: today,
      );

      final replacement = service.planMeal(
        date: today,
        slot: MealType.dinner,
        recipe: omelette,
        servings: 1,
        today: today,
      );

      expect(service.mealPlan.meals, [replacement]);
      expect(service.mealPlan.mealAt(today, MealType.dinner)!.recipe, omelette);
    });
  });

  group('removeMeal', () {
    test('removes a planned meal', () {
      final meal = service.planMeal(
        date: today,
        slot: MealType.dinner,
        recipe: friedRice,
        servings: 2,
        today: today,
      );

      service.removeMeal(meal);

      expect(service.mealPlan.meals, isEmpty);
      expect(service.mealPlan.mealAt(today, MealType.dinner), isNull);
    });

    test('rejects removing a meal that is not in the plan', () {
      final meal = service.planMeal(
        date: today,
        slot: MealType.dinner,
        recipe: friedRice,
        servings: 2,
        today: today,
      );
      service.removeMeal(meal);

      expect(() => service.removeMeal(meal), throwsArgumentError);
    });
  });

  group('requiredIngredients', () {
    test('scales 3 servings of a 2-serving recipe (300 g rice -> 450 g)', () {
      final meal = service.planMeal(
        date: today,
        slot: MealType.dinner,
        recipe: friedRice,
        servings: 3,
        today: today,
      );

      final needed = service.requiredIngredients(meal);

      expect(needed[rice], 450);
      expect(needed[egg], 3);
    });

    test('keeps the same amounts for the recipe servings', () {
      final meal = service.planMeal(
        date: today,
        slot: MealType.dinner,
        recipe: friedRice,
        servings: 2,
        today: today,
      );

      expect(service.requiredIngredients(meal), {rice: 300, egg: 2});
    });
  });
}
