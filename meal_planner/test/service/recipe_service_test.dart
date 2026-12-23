import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/model/ingredient.dart';
import 'package:meal_planner/model/meal_plan.dart';
import 'package:meal_planner/model/meal_type.dart';
import 'package:meal_planner/model/recipe.dart';
import 'package:meal_planner/model/unit.dart';
import 'package:meal_planner/service/meal_plan_service.dart';
import 'package:meal_planner/service/recipe_service.dart';

void main() {
  final rice = Ingredient(id: 'ing1', name: 'Rice', unit: Unit.g);
  final egg = Ingredient(id: 'ing2', name: 'Egg', unit: Unit.pcs);

  late RecipeService service;

  setUp(() {
    service = RecipeService(MealPlan());
  });

  Recipe addFriedRice({int servings = 2, MealType type = MealType.dinner}) {
    return service.addRecipe(
      name: 'Fried rice',
      mealType: type,
      servings: servings,
      ingredients: {rice: 300, egg: 2},
      steps: ['Cook rice', 'Fry with egg'],
    );
  }

  group('addRecipe', () {
    test('adds a valid recipe', () {
      final recipe = addFriedRice();

      expect(service.recipes, [recipe]);
      expect(recipe.name, 'Fried rice');
      expect(recipe.ingredients[rice], 300);
      expect(recipe.steps.length, 2);
      expect(recipe.isStarter, isFalse);
    });

    test('trims the name', () {
      final recipe = service.addRecipe(
        name: '  Omelette  ',
        mealType: MealType.breakfast,
        servings: 1,
        ingredients: {egg: 2},
      );
      expect(recipe.name, 'Omelette');
    });

    test('rejects an empty name', () {
      expect(
        () => service.addRecipe(
          name: '   ',
          mealType: MealType.lunch,
          servings: 2,
          ingredients: {rice: 100},
        ),
        throwsArgumentError,
      );
      expect(service.recipes, isEmpty);
    });

    test('rejects a recipe with no ingredients', () {
      expect(
        () => service.addRecipe(
          name: 'Air',
          mealType: MealType.lunch,
          servings: 2,
          ingredients: {},
        ),
        throwsArgumentError,
      );
      expect(service.recipes, isEmpty);
    });

    test('rejects an ingredient amount of 0 or less', () {
      for (final amount in [0.0, -5.0]) {
        expect(
          () => service.addRecipe(
            name: 'Fried rice',
            mealType: MealType.dinner,
            servings: 2,
            ingredients: {rice: 300, egg: amount},
          ),
          throwsArgumentError,
        );
      }
      expect(service.recipes, isEmpty);
    });

    test('accepts a small positive amount (boundary)', () {
      final recipe = service.addRecipe(
        name: 'Salted rice',
        mealType: MealType.lunch,
        servings: 1,
        ingredients: {rice: 0.1},
      );
      expect(recipe.ingredients[rice], 0.1);
    });

    test('accepts 1 and 20 servings (boundaries)', () {
      expect(addFriedRice(servings: 1).servings, 1);
      expect(addFriedRice(servings: 20).servings, 20);
    });

    test('rejects 0 and 21 servings', () {
      expect(() => addFriedRice(servings: 0), throwsArgumentError);
      expect(() => addFriedRice(servings: 21), throwsArgumentError);
      expect(service.recipes, isEmpty);
    });
  });

  group('updateRecipe', () {
    test('updates every field of an own recipe', () {
      final recipe = addFriedRice();

      service.updateRecipe(
        recipe,
        name: 'Egg fried rice',
        mealType: MealType.lunch,
        servings: 4,
        ingredients: {rice: 600, egg: 4},
        steps: ['One step'],
      );

      expect(recipe.name, 'Egg fried rice');
      expect(recipe.mealType, MealType.lunch);
      expect(recipe.servings, 4);
      expect(recipe.ingredients[rice], 600);
      expect(recipe.steps, ['One step']);
    });

    test('rejects invalid values and keeps the old ones', () {
      final recipe = addFriedRice();

      expect(
        () => service.updateRecipe(
          recipe,
          name: '',
          mealType: MealType.lunch,
          servings: 2,
          ingredients: {rice: 300},
        ),
        throwsArgumentError,
      );
      expect(recipe.name, 'Fried rice');
    });

    test('rejects editing a starter recipe', () {
      final starter = Recipe(
        id: 's1',
        steps: [],
        isStarter: true,
        name: 'Boiled egg',
        mealType: MealType.breakfast,
        servings: 1,
        ingredients: {egg: 1},
      );
      service.recipes.add(starter);

      expect(
        () => service.updateRecipe(
          starter,
          name: 'Changed',
          mealType: MealType.breakfast,
          servings: 1,
          ingredients: {egg: 1},
        ),
        throwsArgumentError,
      );
      expect(starter.name, 'Boiled egg');
    });
  });

  group('deleteRecipe', () {
    test('deletes a recipe and removes its planned meals', () {
      final planService = MealPlanService();
      final mealPlan = planService.mealPlan;
      service = RecipeService(mealPlan);
      final today = DateTime(2026, 11, 20);

      final friedRice = addFriedRice();
      final omelette = service.addRecipe(
        name: 'Omelette',
        mealType: MealType.breakfast,
        servings: 1,
        ingredients: {egg: 2},
      );
      planService.planMeal(
        date: today,
        slot: MealType.dinner,
        recipe: friedRice,
        servings: 2,
        today: today,
      );
      planService.planMeal(
        date: today.add(const Duration(days: 1)),
        slot: MealType.dinner,
        recipe: friedRice,
        servings: 2,
        today: today,
      );
      final keptMeal = planService.planMeal(
        date: today,
        slot: MealType.breakfast,
        recipe: omelette,
        servings: 1,
        today: today,
      );

      service.deleteRecipe(friedRice);

      expect(service.recipes, [omelette]);
      expect(mealPlan.meals, [keptMeal]);
    });

    test('rejects deleting a starter recipe', () {
      final starter = Recipe(
        id: 's1',
        steps: [],
        isStarter: true,
        name: 'Boiled egg',
        mealType: MealType.breakfast,
        servings: 1,
        ingredients: {egg: 1},
      );
      service.recipes.add(starter);

      expect(() => service.deleteRecipe(starter), throwsArgumentError);
      expect(service.recipes, [starter]);
    });

    test('rejects deleting a recipe that is not in the list', () {
      final other = Recipe(
        id: 'x1',
        isStarter: false,
        steps: [],
        name: 'Other',
        mealType: MealType.lunch,
        servings: 1,
        ingredients: {rice: 100},
      );
      expect(() => service.deleteRecipe(other), throwsArgumentError);
    });
  });

  group('isUsedInPlan', () {
    test('is true only while the recipe has a planned meal', () {
      final planService = MealPlanService();
      service = RecipeService(planService.mealPlan);
      final today = DateTime(2026, 11, 20);
      final friedRice = addFriedRice();

      expect(service.isUsedInPlan(friedRice), isFalse);

      final meal = planService.planMeal(
        date: today,
        slot: MealType.dinner,
        recipe: friedRice,
        servings: 2,
        today: today,
      );
      expect(service.isUsedInPlan(friedRice), isTrue);

      planService.removeMeal(meal);
      expect(service.isUsedInPlan(friedRice), isFalse);
    });
  });

  group('filterByMealType', () {
    test('returns only recipes of that meal type', () {
      final dinner = addFriedRice(type: MealType.dinner);
      addFriedRice(type: MealType.lunch);

      expect(service.filterByMealType(MealType.dinner), [dinner]);
    });

    test('returns an empty list when only breakfast recipes exist', () {
      addFriedRice(type: MealType.breakfast);

      expect(service.filterByMealType(MealType.dinner), isEmpty);
    });

    test('returns all recipes when the type is null', () {
      addFriedRice(type: MealType.breakfast);
      addFriedRice(type: MealType.dinner);

      expect(service.filterByMealType(null).length, 2);
    });
  });
}
