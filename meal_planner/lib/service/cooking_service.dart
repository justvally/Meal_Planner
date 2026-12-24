import '../model/ingredient.dart';
import '../model/meal_status.dart';
import '../model/pantry.dart';
import '../model/pantry_batch.dart';
import '../model/planned_meal.dart';
import 'pantry_service.dart';

class CookingService {
  final PantryService pantryService;

  CookingService(this.pantryService);

  Map<Ingredient, double> neededFor(PlannedMeal meal) {
    Map<Ingredient, double> needed = {};
    for (Ingredient ingredient in meal.recipe.ingredients.keys) {
      double recipeAmount = meal.recipe.ingredients[ingredient]!;
      needed[ingredient] = recipeAmount * meal.servings / meal.recipe.servings;
    }
    return needed;
  }

  DateTime onlyDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  bool isFuture(PlannedMeal meal, DateTime today) {
    return onlyDay(meal.date).isAfter(onlyDay(today));
  }

  bool isPast(PlannedMeal meal, DateTime today) {
    return onlyDay(meal.date).isBefore(onlyDay(today));
  }

  Map<Ingredient, double> markAsCooked(PlannedMeal meal, DateTime today) {
    if (meal.isCooked) {
      throw Exception('This meal is already cooked');
    }
    if (isFuture(meal, today)) {
      throw Exception('A meal planned for a future day cannot be cooked');
    }

    Map<Ingredient, double> missing = takeIngredients(pantryService, meal, today);
    meal.isCooked = true;
    return missing;
  }

  Map<Ingredient, double> takeIngredients(PantryService service, PlannedMeal meal, DateTime day) {
    Map<Ingredient, double> missing = {};
    Map<Ingredient, double> needed = neededFor(meal);
    for (Ingredient ingredient in needed.keys) {
      double short = service.deduct(ingredient, needed[ingredient]!, today: day);
      if (short > 0) {
        missing[ingredient] = short;
      }
    }
    return missing;
  }

  Map<Ingredient, double> missingNow(PlannedMeal meal, DateTime today) {
    return takeIngredients(copyPantry(), meal, today);
  }

  PantryService copyPantry() {
    Pantry copy = Pantry();
    for (PantryBatch batch in pantryService.pantry.batches) {
      copy.batches.add(PantryBatch(
        id: batch.id,
        ingredient: batch.ingredient,
        quantity: batch.quantity,
        expiryDate: batch.expiryDate,
        addedDate: batch.addedDate,
      ));
    }
    return PantryService(copy);
  }

  Map<PlannedMeal, Map<Ingredient, double>> checkAvailability(List<PlannedMeal> meals, DateTime today) {
    List<PlannedMeal> upcoming = [];
    for (PlannedMeal meal in meals) {
      if (!meal.isCooked && !isPast(meal, today)) {
        upcoming.add(meal);
      }
    }

    upcoming.sort(compareMeals);

    PantryService copy = copyPantry();
    Map<PlannedMeal, Map<Ingredient, double>> result = {};
    for (PlannedMeal meal in upcoming) {
      result[meal] = takeIngredients(copy, meal, meal.date);
    }
    return result;
  }

  int compareMeals(PlannedMeal a, PlannedMeal b) {
    int byDate = a.date.compareTo(b.date);
    if (byDate != 0) {
      return byDate;
    }
    return a.slot.index.compareTo(b.slot.index);
  }

  Map<Ingredient, double> missingFor(PlannedMeal meal, List<PlannedMeal> meals, DateTime today) {
    if (meal.isCooked) {
      return {};
    }

    if (isPast(meal, today)) {
      return takeIngredients(copyPantry(), meal, today);
    }

    List<PlannedMeal> allMeals = [];
    for (PlannedMeal other in meals) {
      allMeals.add(other);
    }
    if (!allMeals.contains(meal)) {
      allMeals.add(meal);
    }

    Map<PlannedMeal, Map<Ingredient, double>> result = checkAvailability(allMeals, today);
    Map<Ingredient, double>? missing = result[meal];
    return missing != null ? missing : {};
  }

  MealStatus statusOf(PlannedMeal meal, List<PlannedMeal> meals, DateTime today) {
    if (meal.isCooked) {
      return MealStatus.cooked;
    }
    if (missingFor(meal, meals, today).isEmpty) {
      return MealStatus.ready;
    }
    return MealStatus.missing;
  }
}
