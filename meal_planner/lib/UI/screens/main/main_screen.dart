import 'package:flutter/material.dart';

import '../../../service/cooking_service.dart';
import '../../../service/meal_plan_service.dart';
import '../../../service/pantry_service.dart';
import '../../../service/recipe_service.dart';
import '../../widgets/app_bottom_navigation.dart';
import '../meal_plan/meal_plan_screen.dart';
import '../pantry/pantry_screen.dart';
import '../recipes/recipe_list_screen.dart';

class MainScreen extends StatefulWidget {
  final PantryService pantryService;
  final MealPlanService mealPlanService;
  final CookingService cookingService;
  final RecipeService recipeService;

  const MainScreen({
    super.key,
    required this.pantryService,
    required this.mealPlanService,
    required this.cookingService,
    required this.recipeService,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int currentTab = 0;

  void changeTab(int index) {
    setState(() {
      currentTab = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget screen;
    switch (currentTab) {
      case 0:
        screen = PantryScreen(service: widget.pantryService);
        break;
      case 1:
        screen = RecipeListScreen(
          recipeService: widget.recipeService,
          pantryService: widget.pantryService,
        );
        break;
      default:
        screen = MealPlanScreen(
          mealPlanService: widget.mealPlanService,
          cookingService: widget.cookingService,
          recipeService: widget.recipeService,
        );
    }

    return Scaffold(
      body: screen,
      bottomNavigationBar: AppBottomNavigation(currentIndex: currentTab, onTap: changeTab),
    );
  }
}
