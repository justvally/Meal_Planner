import '../model/ingredient.dart';
import '../model/meal_plan.dart';
import '../model/meal_type.dart';
import '../model/recipe.dart';

class RecipeService {
  static const int minServings = 1;
  static const int maxServings = 20;

  final List<Recipe> recipes;

  // Shared with MealPlanService so deleting a recipe also clears its meals.
  final MealPlan mealPlan;

  RecipeService({List<Recipe>? recipes, MealPlan? mealPlan})
      : recipes = recipes ?? [],
        mealPlan = mealPlan ?? MealPlan();

  Recipe addRecipe({
    required String name,
    required MealType mealType,
    required int servings,
    required Map<Ingredient, double> ingredients,
    List<String>? steps,
  }) {
    _validate(name: name, servings: servings, ingredients: ingredients);

    final recipe = Recipe(
      name: name.trim(),
      mealType: mealType,
      servings: servings,
      ingredients: ingredients,
      steps: steps,
    );
    recipes.add(recipe);
    return recipe;
  }

  // Replaces the recipe's details. Starter recipes cannot be edited.
  Recipe updateRecipe(
    Recipe recipe, {
    required String name,
    required MealType mealType,
    required int servings,
    required Map<Ingredient, double> ingredients,
    List<String>? steps,
  }) {
    _checkEditable(recipe);
    _validate(name: name, servings: servings, ingredients: ingredients);

    recipe
      ..name = name.trim()
      ..mealType = mealType
      ..servings = servings
      ..ingredients = Map.of(ingredients)
      ..steps = List.of(steps ?? []);
    return recipe;
  }

  // Deletes the recipe and every planned meal that uses it.
  // Starter recipes cannot be deleted.
  void deleteRecipe(Recipe recipe) {
    _checkEditable(recipe);
    mealPlan.meals.removeWhere((meal) => meal.recipe.id == recipe.id);
    recipes.remove(recipe);
  }

  // Returns the recipes of one meal type, or all recipes when type is null.
  List<Recipe> filterByMealType(MealType? type) {
    if (type == null) return List.of(recipes);
    return recipes.where((recipe) => recipe.mealType == type).toList();
  }

  void _checkEditable(Recipe recipe) {
    if (!recipes.contains(recipe)) {
      throw ArgumentError('This recipe does not exist.');
    }
    if (recipe.isStarter) {
      throw ArgumentError('Starter recipes cannot be changed or deleted.');
    }
  }

  void _validate({
    required String name,
    required int servings,
    required Map<Ingredient, double> ingredients,
  }) {
    if (name.trim().isEmpty) {
      throw ArgumentError('A recipe needs a name.');
    }
    if (ingredients.isEmpty) {
      throw ArgumentError('A recipe needs at least 1 ingredient.');
    }
    if (ingredients.values.any((amount) => amount <= 0)) {
      throw ArgumentError('Every ingredient amount must be more than 0.');
    }
    if (servings < minServings || servings > maxServings) {
      throw ArgumentError(
          'Servings must be between $minServings and $maxServings.');
    }
  }
}
