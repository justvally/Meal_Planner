import 'model/ingredient.dart';
import 'model/meal_type.dart';
import 'model/recipe.dart';
import 'model/unit.dart';
import 'service/pantry_service.dart';
import 'service/recipe_service.dart';

// Returns the pantry ingredient with this name, or creates it.
Ingredient findOrCreate(PantryService pantryService, String name, Unit unit) {
  for (Ingredient ingredient in pantryService.pantry.ingredients) {
    if (ingredient.name.toLowerCase() == name.trim().toLowerCase()) {
      return ingredient;
    }
  }
  return pantryService.createIngredient(name, unit);
}

// Adds the starter recipes. They are read-only, so they are added straight
// to the list instead of through addRecipe.
void loadStarterRecipes(RecipeService recipeService, PantryService pantryService) {
  Ingredient rice = findOrCreate(pantryService, 'Rice', Unit.g);
  Ingredient egg = findOrCreate(pantryService, 'Egg', Unit.pcs);
  Ingredient carrot = findOrCreate(pantryService, 'Carrot', Unit.pcs);
  Ingredient milk = findOrCreate(pantryService, 'Milk', Unit.ml);
  Ingredient chicken = findOrCreate(pantryService, 'Chicken', Unit.g);
  Ingredient potato = findOrCreate(pantryService, 'Potato', Unit.pcs);
  Ingredient tofu = findOrCreate(pantryService, 'Tofu', Unit.g);
  Ingredient misoPaste = findOrCreate(pantryService, 'Miso paste', Unit.g);

  recipeService.recipes.add(Recipe(
    id: 'starter1',
    isStarter: true,
    name: 'Fried Rice',
    mealType: MealType.dinner,
    servings: 2,
    ingredients: {rice: 300, egg: 2, carrot: 1},
    steps: ['Cook the rice', 'Fry the eggs', 'Mix everything together'],
  ));

  recipeService.recipes.add(Recipe(
    id: 'starter2',
    isStarter: true,
    name: 'Omelette',
    mealType: MealType.breakfast,
    servings: 1,
    ingredients: {egg: 2, milk: 30},
    steps: ['Beat the eggs with the milk', 'Cook in a hot pan', 'Fold and serve'],
  ));

  recipeService.recipes.add(Recipe(
    id: 'starter3',
    isStarter: true,
    name: 'Chicken Soup',
    mealType: MealType.dinner,
    servings: 2,
    ingredients: {chicken: 300, carrot: 2, potato: 2},
    steps: ['Boil the chicken', 'Add carrot and potato', 'Simmer for 20 minutes'],
  ));

  recipeService.recipes.add(Recipe(
    id: 'starter4',
    isStarter: true,
    name: 'Miso Soup',
    mealType: MealType.breakfast,
    servings: 2,
    ingredients: {tofu: 150, misoPaste: 30},
    steps: ['Heat water', 'Stir in the miso paste', 'Add the tofu and warm through'],
  ));
}
