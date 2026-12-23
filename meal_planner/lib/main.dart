import 'package:flutter/material.dart';

import 'model/pantry.dart';
import 'model/unit.dart';
import 'service/cooking_service.dart';
import 'service/meal_plan_service.dart';
import 'service/pantry_service.dart';
import 'service/recipe_service.dart';
import 'starter_recipes.dart';
import 'UI/app_theme.dart';
import 'UI/screens/main/main_screen.dart';

final PantryService pantryService = PantryService(Pantry());
final MealPlanService mealPlanService = MealPlanService();
final CookingService cookingService = CookingService(pantryService);
final RecipeService recipeService = RecipeService(mealPlanService.mealPlan);

void main() {
  loadStarterRecipes(recipeService, pantryService);
  pantryService.addBatch(
    ingredient: findOrCreate(pantryService, 'Egg', Unit.pcs),
    quantity: 12,
    expiryDate: DateTime.now().add(const Duration(days: 7)),
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Meal Planner',
      theme: AppTheme.theme(),
      debugShowCheckedModeBanner: false,
      home: MainScreen(
        pantryService: pantryService,
        mealPlanService: mealPlanService,
        cookingService: cookingService,
        recipeService: recipeService,
      ),
    );
  }
}
