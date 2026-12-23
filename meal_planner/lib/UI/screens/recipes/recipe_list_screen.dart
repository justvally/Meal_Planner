import 'package:flutter/material.dart';

import '../../../model/meal_type.dart';
import '../../../model/recipe.dart';
import '../../../service/pantry_service.dart';
import '../../../service/recipe_service.dart';
import '../../widgets/app_button.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/meal_type_filter_bar.dart';
import '../../widgets/recipe_tile.dart';
import 'recipe_detail_screen.dart';
import 'recipe_form_screen.dart';

class RecipeListScreen extends StatefulWidget {
  final RecipeService recipeService;
  final PantryService pantryService;

  const RecipeListScreen({super.key, required this.recipeService, required this.pantryService});

  @override
  State<RecipeListScreen> createState() => _RecipeListScreenState();
}

class _RecipeListScreenState extends State<RecipeListScreen> {
  MealType? filter;

  void changeFilter(MealType? type) {
    setState(() {
      filter = type;
    });
  }

  void showAll() {
    changeFilter(null);
  }

  void openRecipe(Recipe recipe) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RecipeDetailScreen(
          recipe: recipe,
          recipeService: widget.recipeService,
          pantryService: widget.pantryService,
        ),
      ),
    );
    setState(() {});
  }

  void openNewRecipe() async {
    int countBefore = widget.recipeService.recipes.length;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RecipeFormScreen(
          recipeService: widget.recipeService,
          pantryService: widget.pantryService,
        ),
      ),
    );
    setState(() {});

    if (widget.recipeService.recipes.length > countBefore) {
      openRecipe(widget.recipeService.recipes.last);
    }
  }

  @override
  Widget build(BuildContext context) {
    List<Recipe> recipes = widget.recipeService.filterByMealType(filter);

    List<Widget> children = [];
    children.add(MealTypeFilterBar(selectedType: filter, onChanged: changeFilter));
    children.add(const SizedBox(height: 8));

    if (recipes.isEmpty) {
      String? actionLabel = filter != null ? 'Show all' : null;
      children.add(EmptyState(message: 'No recipes found', actionLabel: actionLabel, onAction: showAll));
    }

    for (Recipe recipe in recipes) {
      children.add(RecipeTile(
        recipe: recipe,
        onTap: () {
          openRecipe(recipe);
        },
      ));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Recipes')),
      body: ListView(padding: const EdgeInsets.all(16), children: children),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: AppButton(label: '+ New recipe', onPressed: openNewRecipe),
        ),
      ),
    );
  }
}
