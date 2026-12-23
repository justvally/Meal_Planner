import 'package:flutter/material.dart';

import '../../../model/ingredient.dart';
import '../../../model/meal_type.dart';
import '../../../model/recipe.dart';
import '../../../service/pantry_service.dart';
import '../../../service/recipe_service.dart';
import '../../app_theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/field_label.dart';
import '../../widgets/meal_type_selector.dart';
import '../../widgets/servings_field.dart';
import '../pantry/pantry_format.dart';
import 'ingredient_input_row.dart';

class RecipeFormScreen extends StatefulWidget {
  final RecipeService recipeService;
  final PantryService pantryService;
  final Recipe? recipe;

  const RecipeFormScreen({
    super.key,
    required this.recipeService,
    required this.pantryService,
    this.recipe,
  });

  @override
  State<RecipeFormScreen> createState() => _RecipeFormScreenState();
}

class _RecipeFormScreenState extends State<RecipeFormScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController stepsController = TextEditingController();
  MealType mealType = MealType.breakfast;
  int servings = 1;

  List<Ingredient?> rowIngredients = [];
  List<TextEditingController> rowNameControllers = [];
  List<TextEditingController> rowControllers = [];

  String? nameError;
  String? ingredientError;
  String? error;

  @override
  void initState() {
    super.initState();
    Recipe? recipe = widget.recipe;

    if (recipe == null) {
      addRow();
      return;
    }

    nameController.text = recipe.name;
    mealType = recipe.mealType;
    servings = recipe.servings;
    for (Ingredient ingredient in recipe.ingredients.keys) {
      rowIngredients.add(ingredient);
      rowNameControllers.add(TextEditingController(text: ingredient.name));
      rowControllers.add(TextEditingController(text: numberText(recipe.ingredients[ingredient]!)));
    }
    stepsController.text = recipe.steps.join('\n');
  }

  @override
  void dispose() {
    nameController.dispose();
    stepsController.dispose();
    for (TextEditingController controller in rowNameControllers) {
      controller.dispose();
    }
    for (TextEditingController controller in rowControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void addRow() {
    rowIngredients.add(null);
    rowNameControllers.add(TextEditingController());
    rowControllers.add(TextEditingController());
  }

  void onAddRow() {
    setState(() {
      addRow();
    });
  }

  void removeRow(int index) {
    setState(() {
      rowIngredients.removeAt(index);
      rowNameControllers.removeAt(index);
      rowControllers.removeAt(index);
    });
  }

  void chooseIngredient(int index, Ingredient? ingredient) {
    setState(() {
      rowIngredients[index] = ingredient;
    });
  }

  List<String> readSteps() {
    List<String> steps = [];
    for (String line in stepsController.text.split('\n')) {
      if (line.trim().isNotEmpty) {
        steps.add(line.trim());
      }
    }
    return steps;
  }

  Map<Ingredient, double>? readIngredients() {
    Map<Ingredient, double> ingredients = {};

    for (int i = 0; i < rowIngredients.length; i++) {
      if (rowIngredients[i] != null && rowNameControllers[i].text != rowIngredients[i]!.name) {
        rowIngredients[i] = null;
      }

      Ingredient? ingredient = rowIngredients[i];
      double? quantity = double.tryParse(rowControllers[i].text);

      if (ingredient == null) {
        ingredientError = rowIngredients.length == 1 ? 'Add at least 1 ingredient' : 'Choose an ingredient in every row';
        return null;
      }
      if (quantity == null || quantity <= 0) {
        ingredientError = 'Quantity of ${ingredient.name} must be greater than 0';
        return null;
      }
      if (ingredients.containsKey(ingredient)) {
        ingredientError = '${ingredient.name} is added twice';
        return null;
      }
      ingredients[ingredient] = quantity;
    }

    if (ingredients.isEmpty) {
      ingredientError = 'Add at least 1 ingredient';
      return null;
    }
    return ingredients;
  }

  void save() {
    nameError = null;
    ingredientError = null;
    error = null;

    if (nameController.text.trim().isEmpty) {
      nameError = 'Name is required';
    }
    Map<Ingredient, double>? ingredients = readIngredients();

    if (nameError != null || ingredients == null) {
      setState(() {});
      return;
    }

    try {
      if (widget.recipe == null) {
        widget.recipeService.addRecipe(
          name: nameController.text,
          mealType: mealType,
          servings: servings,
          ingredients: ingredients,
          steps: readSteps(),
        );
      } else {
        widget.recipeService.updateRecipe(
          widget.recipe!,
          name: nameController.text,
          mealType: mealType,
          servings: servings,
          ingredients: ingredients,
          steps: readSteps(),
        );
      }
      Navigator.pop(context);
    } on ArgumentError catch (e) {
      setState(() {
        error = e.message.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    String title = widget.recipe == null ? 'New Recipe' : 'Edit Recipe';
    List<Ingredient> choices = widget.pantryService.pantry.ingredients;

    List<Widget> children = [];

    children.add(const FieldLabel('Name'));
    children.add(TextField(
      controller: nameController,
      decoration: InputDecoration(hintText: 'e.g. Fried rice', errorText: nameError),
    ));

    children.add(const FieldLabel('Meal type'));
    children.add(MealTypeSelector(
      selectedType: mealType,
      onChanged: (MealType type) {
        setState(() {
          mealType = type;
        });
      },
    ));

    children.add(const FieldLabel('Servings'));
    children.add(ServingsField(
      value: servings,
      onChanged: (int value) {
        setState(() {
          servings = value;
        });
      },
    ));

    children.add(const FieldLabel('Ingredients'));
    for (int i = 0; i < rowIngredients.length; i++) {
      children.add(IngredientInputRow(
        choices: choices,
        selected: rowIngredients[i],
        ingredientController: rowNameControllers[i],
        quantityController: rowControllers[i],
        onIngredientChanged: (Ingredient? ingredient) {
          chooseIngredient(i, ingredient);
        },
        onRemove: () {
          removeRow(i);
        },
      ));
    }
    if (ingredientError != null) {
      children.add(Text(ingredientError!, style: const TextStyle(color: AppTheme.missing, fontSize: 13)));
    }
    children.add(Align(
      alignment: Alignment.centerLeft,
      child: InkWell(
        onTap: onAddRow,
        child: const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Text(
            '+ Add ingredient',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, decoration: TextDecoration.underline),
          ),
        ),
      ),
    ));

    children.add(const FieldLabel('Steps (one per line)'));
    children.add(TextField(
      controller: stepsController,
      minLines: 3,
      maxLines: 6,
      decoration: const InputDecoration(hintText: '1. ...'),
    ));

    String errorText = error != null ? error! : '';
    children.add(Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(errorText, style: const TextStyle(color: AppTheme.missing, fontSize: 13)),
    ));

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(padding: const EdgeInsets.all(16), children: children),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: AppButton(label: 'Save', onPressed: save, width: 200),
        ),
      ),
    );
  }
}
