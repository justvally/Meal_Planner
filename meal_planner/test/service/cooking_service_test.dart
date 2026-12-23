import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/model/ingredient.dart';
import 'package:meal_planner/model/meal_type.dart';
import 'package:meal_planner/model/pantry.dart';
import 'package:meal_planner/model/planned_meal.dart';
import 'package:meal_planner/model/recipe.dart';
import 'package:meal_planner/model/unit.dart';
import 'package:meal_planner/service/cooking_service.dart';
import 'package:meal_planner/service/pantry_service.dart';

void main() {
  late Pantry pantry;
  late PantryService pantryService;
  late CookingService cookingService;
  late Ingredient rice;
  late Ingredient chicken;
  late Recipe friedRice;
  late Recipe chickenSoup;

  DateTime yesterday = DateTime(2026, 11, 19);
  DateTime today = DateTime(2026, 11, 20);
  DateTime tomorrow = DateTime(2026, 11, 21);

  setUp(() {
    pantry = Pantry();
    pantryService = PantryService(pantry);
    cookingService = CookingService(pantryService);
    rice = pantryService.createIngredient('Rice', Unit.g);
    chicken = pantryService.createIngredient('Chicken', Unit.g);

    friedRice = Recipe(
      id: 'r1',
      isStarter: true,
      name: 'Fried Rice',
      mealType: MealType.dinner,
      servings: 2,
      ingredients: {rice: 300},
      steps: ['Fry the rice'],
    );
    chickenSoup = Recipe(
      id: 'r2',
      isStarter: true,
      name: 'Chicken Soup',
      mealType: MealType.dinner,
      servings: 1,
      ingredients: {chicken: 400},
      steps: ['Boil the chicken'],
    );
  });

  PlannedMeal makeMeal(Recipe recipe, DateTime date, int servings) {
    return PlannedMeal(id: 'm1', date: date, slot: MealType.dinner, recipe: recipe, servings: servings);
  }

  test("Cooking 1: cooking today's meal deducts the ingredients, scaled to servings", () {
    pantryService.addBatch(ingredient: rice, quantity: 1000);
    PlannedMeal meal = makeMeal(friedRice, today, 3);

    cookingService.markAsCooked(meal, today);

    expect(meal.isCooked, true);
    expect(pantry.batches[0].quantity, 550);
  });

  test('Cooking 2: a future meal cannot be cooked', () {
    pantryService.addBatch(ingredient: rice, quantity: 1000);
    PlannedMeal meal = makeMeal(friedRice, tomorrow, 2);

    expect(() => cookingService.markAsCooked(meal, today), throwsException);
    expect(meal.isCooked, false);
    expect(pantry.batches[0].quantity, 1000);
  });

  test('Cooking 3: the same meal cannot be cooked twice', () {
    pantryService.addBatch(ingredient: rice, quantity: 1000);
    PlannedMeal meal = makeMeal(friedRice, today, 2);
    cookingService.markAsCooked(meal, today);

    expect(() => cookingService.markAsCooked(meal, today), throwsException);
    expect(pantry.batches[0].quantity, 700);
  });

  test('Cooking 4: two meals need 400 g chicken each, 500 g in stock: second is missing 300 g', () {
    pantryService.addBatch(ingredient: chicken, quantity: 500);
    PlannedMeal first = makeMeal(chickenSoup, today, 1);
    PlannedMeal second = makeMeal(chickenSoup, tomorrow, 1);

    Map<PlannedMeal, Map<Ingredient, double>> result = cookingService.checkAvailability([first, second], today);

    expect(result[first], {});
    expect(result[second], {chicken: 300});
    expect(pantry.batches[0].quantity, 500);
  });

  test('Cooking 5: a meal needs 450 g rice with only 200 g: rice stops at 0, 250 g missing', () {
    pantryService.addBatch(ingredient: rice, quantity: 200);
    PlannedMeal meal = makeMeal(friedRice, today, 3);

    Map<Ingredient, double> missing = cookingService.markAsCooked(meal, today);

    expect(missing, {rice: 250});
    expect(pantry.batches.length, 0);
  });

  test('Rule 3.5: rice that expired yesterday is not counted', () {
    pantryService.addBatch(ingredient: rice, quantity: 1000, expiryDate: yesterday, confirmExpired: true);
    PlannedMeal meal = makeMeal(friedRice, today, 2);

    Map<PlannedMeal, Map<Ingredient, double>> result = cookingService.checkAvailability([meal], today);

    expect(result[meal], {rice: 300});
  });

  test('Rule 3.5: rice that expires today still counts today, but not for a meal tomorrow', () {
    pantryService.addBatch(ingredient: rice, quantity: 1000, expiryDate: today, confirmExpired: true);
    PlannedMeal todayMeal = makeMeal(friedRice, today, 2);
    PlannedMeal tomorrowMeal = makeMeal(friedRice, tomorrow, 2);

    Map<PlannedMeal, Map<Ingredient, double>> result = cookingService.checkAvailability([todayMeal, tomorrowMeal], today);

    expect(result[todayMeal], {});
    expect(result[tomorrowMeal], {rice: 300});
  });
}
