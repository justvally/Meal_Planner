import '../model/ingredient.dart';
import '../model/meal_plan.dart';
import '../model/meal_type.dart';
import '../model/planned_meal.dart';
import '../model/recipe.dart';

class RecipeService {
  static const int minServings = 1;
  static const int maxServings = 20;

  final List<Recipe> recipes = [];

  final MealPlan mealPlan;

  int _nextId = 1;

  RecipeService(this.mealPlan);

  Recipe addRecipe({
    required String name,
    required MealType mealType,
    required int servings,
    required Map<Ingredient, double> ingredients,
    List<String> steps = const [],
  }) {
    validate(name, servings, ingredients);

    Recipe recipe = Recipe(
      id: 'recipe$_nextId',
      isStarter: false,
      name: name.trim(),
      mealType: mealType,
      servings: servings,
      ingredients: Map.of(ingredients),
      steps: List.of(steps),
    );
    _nextId++;
    recipes.add(recipe);
    return recipe;
  }

  Recipe updateRecipe(
    Recipe recipe, {
    required String name,
    required MealType mealType,
    required int servings,
    required Map<Ingredient, double> ingredients,
    List<String> steps = const [],
  }) {
    checkEditable(recipe);
    validate(name, servings, ingredients);

    recipe.name = name.trim();
    recipe.mealType = mealType;
    recipe.servings = servings;
    recipe.ingredients = Map.of(ingredients);
    recipe.steps = List.of(steps);
    return recipe;
  }

  void deleteRecipe(Recipe recipe) {
    checkEditable(recipe);

    List<PlannedMeal> toRemove = [];
    for (PlannedMeal meal in mealPlan.meals) {
      if (meal.recipe.id == recipe.id) {
        toRemove.add(meal);
      }
    }
    for (PlannedMeal meal in toRemove) {
      mealPlan.meals.remove(meal);
    }

    recipes.remove(recipe);
  }

  List<Recipe> filterByMealType(MealType? type) {
    List<Recipe> result = [];
    for (Recipe recipe in recipes) {
      if (type == null || recipe.mealType == type) {
        result.add(recipe);
      }
    }
    return result;
  }

  bool isUsedInPlan(Recipe recipe) {
    for (PlannedMeal meal in mealPlan.meals) {
      if (meal.recipe.id == recipe.id) {
        return true;
      }
    }
    return false;
  }

  void checkEditable(Recipe recipe) {
    if (!recipes.contains(recipe)) {
      throw ArgumentError('This recipe does not exist.');
    }
    if (recipe.isStarter) {
      throw ArgumentError('Starter recipes cannot be changed or deleted.');
    }
  }

  void validate(String name, int servings, Map<Ingredient, double> ingredients) {
    if (name.trim().isEmpty) {
      throw ArgumentError('A recipe needs a name.');
    }
    if (ingredients.isEmpty) {
      throw ArgumentError('A recipe needs at least 1 ingredient.');
    }
    for (double amount in ingredients.values) {
      if (amount <= 0) {
        throw ArgumentError('Every ingredient amount must be more than 0.');
      }
    }
    if (servings < minServings || servings > maxServings) {
      throw ArgumentError('Servings must be between $minServings and $maxServings.');
    }
  }
}
