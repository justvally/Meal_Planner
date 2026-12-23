import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/model/ingredient.dart';
import 'package:meal_planner/model/meal_type.dart';
import 'package:meal_planner/model/planned_meal.dart';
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
      id: 'r1',
      isStarter: false,
      steps: [],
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
      expect(service.mealsAt(tomorrow, MealType.dinner), [meal]);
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

    test('accepts 20 servings and rejects 21 (boundary)', () {
      final meal = service.planMeal(
        date: today,
        slot: MealType.dinner,
        recipe: friedRice,
        servings: 20,
        today: today,
      );
      expect(meal.servings, 20);

      expect(
        () => service.planMeal(
          date: today,
          slot: MealType.dinner,
          recipe: friedRice,
          servings: 21,
          today: today,
        ),
        throwsArgumentError,
      );
      expect(service.mealPlan.meals, [meal]);
    });

    test('keeps both meals when a slot is already filled', () {
      final omelette = Recipe(
        id: 'r2',
        isStarter: false,
        steps: [],
        name: 'Omelette',
        mealType: MealType.dinner,
        servings: 1,
        ingredients: {egg: 2},
      );
      final first = service.planMeal(
        date: today,
        slot: MealType.dinner,
        recipe: friedRice,
        servings: 2,
        today: today,
      );

      final second = service.planMeal(
        date: today,
        slot: MealType.dinner,
        recipe: omelette,
        servings: 1,
        today: today,
      );

      expect(service.mealPlan.meals, [first, second]);
      expect(service.mealsAt(today, MealType.dinner), [first, second]);
    });
  });

  group('mealsForWeek', () {
    PlannedMeal plan(DateTime date, MealType slot) => service.planMeal(
          date: date,
          slot: slot,
          recipe: friedRice,
          servings: 2,
          today: today,
        );

    test('returns the week ordered by day, then slot, then planning order',
        () {
      // Planned out of order on purpose.
      final day2Dinner = plan(DateTime(2026, 11, 21), MealType.dinner);
      final day1Dinner = plan(DateTime(2026, 11, 20), MealType.dinner);
      final day2Breakfast = plan(DateTime(2026, 11, 21), MealType.breakfast);
      final day1Lunch = plan(DateTime(2026, 11, 20), MealType.lunch);
      final day2Dinner2 = plan(DateTime(2026, 11, 21), MealType.dinner);

      expect(service.mealsForWeek(today), [
        day1Lunch,
        day1Dinner,
        day2Breakfast,
        day2Dinner,
        day2Dinner2,
      ]);
    });

    test('includes the 7th day and leaves out the 8th (boundary)', () {
      final lastDay = plan(DateTime(2026, 11, 26), MealType.dinner);
      plan(DateTime(2026, 11, 27), MealType.breakfast);

      expect(service.mealsForWeek(today), [lastDay]);
    });

    test('leaves out days before the week start', () {
      plan(today, MealType.dinner);

      expect(service.mealsForWeek(DateTime(2026, 11, 21)), isEmpty);
    });

    test('works across a month end', () {
      final dec1 = plan(DateTime(2026, 12, 1), MealType.lunch);

      expect(service.mealsForWeek(DateTime(2026, 11, 28)), [dec1]);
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
      expect(service.mealsAt(today, MealType.dinner), isEmpty);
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
