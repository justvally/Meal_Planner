import 'package:flutter/material.dart';

import '../../../model/meal_type.dart';
import '../../../model/recipe.dart';
import '../../../service/meal_plan_service.dart';
import '../../../service/pantry_service.dart';
import '../../../service/recipe_service.dart';
import '../../app_theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/date_field.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/field_label.dart';
import '../../widgets/meal_type_filter_bar.dart';
import '../../widgets/meal_type_selector.dart';
import '../../widgets/recipe_tile.dart';
import '../../widgets/servings_field.dart';
import '../recipes/recipe_form_screen.dart';

class AddMealScreen extends StatefulWidget {
  final MealPlanService mealPlanService;
  final RecipeService recipeService;
  final PantryService pantryService;

  final DateTime? today;

  const AddMealScreen({
    super.key,
    required this.mealPlanService,
    required this.recipeService,
    required this.pantryService,
    this.today,
  });

  @override
  State<AddMealScreen> createState() => _AddMealScreenState();
}

class _AddMealScreenState extends State<AddMealScreen> {
  DateTime? date;
  MealType slot = MealType.breakfast;
  MealType? filter;
  Recipe? recipe;
  int servings = 1;
  String? error;

  DateTime getToday() {
    DateTime now = widget.today != null ? widget.today! : DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void initState() {
    super.initState();
    date = getToday();
  }

  bool isPastDay() {
    if (date == null) {
      return false;
    }
    DateTime day = DateTime(date!.year, date!.month, date!.day);
    return day.isBefore(getToday());
  }

  void selectRecipe(Recipe chosen) {
    setState(() {
      recipe = chosen;
      servings = chosen.servings;
      error = null;
    });
  }

  void openNewRecipe() async {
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
  }

  void showError(String message) {
    setState(() {
      error = message;
    });
  }

  void addToPlan() {
    if (date == null) {
      showError('Choose a date');
      return;
    }
    if (isPastDay()) {
      return;
    }
    if (recipe == null) {
      showError('Choose a recipe');
      return;
    }

    try {
      widget.mealPlanService.planMeal(
        date: date!,
        slot: slot,
        recipe: recipe!,
        servings: servings,
        today: getToday(),
      );
      Navigator.pop(context);
    } on ArgumentError catch (e) {
      showError(e.message.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> children = [];

    children.add(DateField(
      label: 'Date',
      value: date,
      onChanged: (DateTime? picked) {
        setState(() {
          date = picked;
          error = null;
        });
      },
    ));
    if (isPastDay()) {
      children.add(const Padding(
        padding: EdgeInsets.only(top: 4),
        child: Text("Past days can't be planned", style: TextStyle(color: AppTheme.missing, fontSize: 13)),
      ));
    }

    children.add(const FieldLabel('Slot'));
    children.add(MealTypeSelector(
      selectedType: slot,
      onChanged: (MealType type) {
        setState(() {
          slot = type;
        });
      },
    ));

    children.add(const FieldLabel('Recipe'));
    if (widget.recipeService.recipes.isEmpty) {
      children.add(EmptyState(message: 'No recipes yet', actionLabel: '+ Add recipe', onAction: openNewRecipe));
    } else {
      children.add(MealTypeFilterBar(
        selectedType: filter,
        onChanged: (MealType? type) {
          setState(() {
            filter = type;
          });
        },
      ));
      children.add(const SizedBox(height: 8));

      List<Recipe> recipes = widget.recipeService.filterByMealType(filter);
      if (recipes.isEmpty) {
        children.add(const Padding(
          padding: EdgeInsets.all(16),
          child: Text('No recipes found', textAlign: TextAlign.center, style: AppTheme.subtle),
        ));
      }
      for (Recipe item in recipes) {
        children.add(RecipeTile(
          recipe: item,
          isSelected: item == recipe,
          onTap: () {
            selectRecipe(item);
          },
        ));
      }
    }

    children.add(const FieldLabel('Servings'));
    children.add(ServingsField(
      value: servings,
      onChanged: (int value) {
        setState(() {
          servings = value;
        });
      },
    ));

    String errorText = error != null ? error! : '';
    children.add(Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(errorText, style: const TextStyle(color: AppTheme.missing, fontSize: 13)),
    ));

    return Scaffold(
      appBar: AppBar(title: const Text('Plan Meal')),
      body: ListView(padding: const EdgeInsets.all(16), children: children),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: AppButton(label: 'Add to plan', onPressed: addToPlan, width: 200),
        ),
      ),
    );
  }
}
