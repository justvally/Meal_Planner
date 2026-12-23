import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/UI/screens/meal_plan/meal_plan_screen.dart';
import 'package:meal_planner/UI/screens/recipes/recipe_list_screen.dart';
import 'package:meal_planner/model/meal_type.dart';
import 'package:meal_planner/model/pantry.dart';
import 'package:meal_planner/model/recipe.dart';
import 'package:meal_planner/model/unit.dart';
import 'package:meal_planner/service/cooking_service.dart';
import 'package:meal_planner/service/meal_plan_service.dart';
import 'package:meal_planner/service/pantry_service.dart';
import 'package:meal_planner/service/recipe_service.dart';
import 'package:meal_planner/starter_recipes.dart';

void main() {
  // Wednesday, so the week shown is Mon 16 – Sun 22 Nov.
  final today = DateTime(2026, 11, 18);

  late PantryService pantryService;
  late MealPlanService mealPlanService;
  late RecipeService recipeService;
  late CookingService cookingService;

  setUp(() {
    pantryService = PantryService(Pantry());
    mealPlanService = MealPlanService();
    recipeService = RecipeService(mealPlanService.mealPlan);
    cookingService = CookingService(pantryService);
    loadStarterRecipes(recipeService, pantryService);
  });

  Widget recipeList() => MaterialApp(
        home: RecipeListScreen(recipeService: recipeService, pantryService: pantryService),
      );

  Widget mealPlan() => MaterialApp(
        home: MealPlanScreen(
          mealPlanService: mealPlanService,
          cookingService: cookingService,
          recipeService: recipeService,
          today: today,
        ),
      );

  group('starter recipes', () {
    test('are loaded as read-only and share pantry ingredients', () {
      expect(recipeService.recipes.length, 4);
      expect(recipeService.recipes.every((Recipe r) => r.isStarter), isTrue);
      // Egg is used by two recipes but only created once, and the lookup
      // ignores case.
      int countBefore = pantryService.pantry.ingredients.length;
      expect(findOrCreate(pantryService, 'egg', Unit.pcs).name, 'Egg');
      expect(pantryService.pantry.ingredients.length, countBefore);
    });
  });

  group('US-4 browse recipes', () {
    testWidgets('filters by meal type', (tester) async {
      await tester.pumpWidget(recipeList());
      expect(find.text('Fried Rice'), findsOneWidget);
      expect(find.text('Omelette'), findsOneWidget);

      await tester.tap(find.text('Breakfast'));
      await tester.pumpAndSettle();
      expect(find.text('Omelette'), findsOneWidget);
      expect(find.text('Fried Rice'), findsNothing);
    });

    testWidgets('starter recipe details are read-only', (tester) async {
      await tester.pumpWidget(recipeList());
      await tester.tap(find.text('Fried Rice'));
      await tester.pumpAndSettle();

      expect(find.text('Starter · read-only'), findsOneWidget);
      expect(find.text('Cook the rice'), findsOneWidget);
      expect(find.text('Edit'), findsNothing);
      expect(find.text('Delete'), findsNothing);
    });
  });

  group('US-5 add my own recipe', () {
    testWidgets('shows errors when name and ingredient are missing', (tester) async {
      await tester.pumpWidget(recipeList());
      await tester.tap(find.text('+ New recipe'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Name is required'), findsOneWidget);
      expect(find.text('Add at least 1 ingredient'), findsOneWidget);
      expect(recipeService.recipes.length, 4);
    });

    testWidgets('can delete an own recipe from its details', (tester) async {
      Recipe curry = recipeService.addRecipe(
        name: "Mom's Curry",
        mealType: MealType.dinner,
        servings: 4,
        ingredients: {pantryService.pantry.ingredients.first: 100},
      );
      await tester.pumpWidget(recipeList());
      await tester.tap(find.text("Mom's Curry"));
      await tester.pumpAndSettle();
      expect(find.text('Mine'), findsOneWidget);

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(recipeService.recipes.contains(curry), isFalse);
      expect(find.text('Recipes'), findsOneWidget);
      expect(find.text("Mom's Curry"), findsNothing);
    });
  });

  group('US-6 plan meals', () {
    testWidgets('shows the week and its planned meals by slot', (tester) async {
      mealPlanService.planMeal(
        date: DateTime(2026, 11, 19),
        slot: MealType.breakfast,
        recipe: recipeService.recipes[1],
        servings: 1,
        today: today,
      );
      await tester.pumpWidget(mealPlan());

      expect(find.text('16 – 22 Nov'), findsOneWidget);
      expect(find.text('Thu 19 Nov'), findsOneWidget);
      expect(find.text('Omelette'), findsOneWidget);
      expect(find.text('No meals planned'), findsNWidgets(6));
    });

    testWidgets('adds a meal through the Plan Meal screen', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(mealPlan());
      await tester.tap(find.text('+ Add meal'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Fried Rice'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add to plan'));
      await tester.pumpAndSettle();

      expect(mealPlanService.mealPlan.meals.length, 1);
      expect(mealPlanService.mealPlan.meals.first.servings, 2);
      expect(find.text('Meal Plan'), findsOneWidget);
      expect(find.text('Fried Rice'), findsOneWidget);
    });
  });
}
