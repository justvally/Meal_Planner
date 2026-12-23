import 'package:flutter/material.dart';

import '../../../model/ingredient.dart';
import '../../../model/recipe.dart';
import '../../../service/pantry_service.dart';
import '../../../service/recipe_service.dart';
import '../../app_theme.dart';
import '../../meal_type_text.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/field_label.dart';
import '../../widgets/image_placeholder.dart';
import '../../widgets/ingredient_row.dart';
import '../pantry/pantry_format.dart';
import 'recipe_form_screen.dart';
import 'step_tile.dart';

class RecipeDetailScreen extends StatefulWidget {
  final Recipe recipe;
  final RecipeService recipeService;
  final PantryService pantryService;

  const RecipeDetailScreen({
    super.key,
    required this.recipe,
    required this.recipeService,
    required this.pantryService,
  });

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  void edit() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RecipeFormScreen(
          recipeService: widget.recipeService,
          pantryService: widget.pantryService,
          recipe: widget.recipe,
        ),
      ),
    );
    setState(() {});
  }

  void delete() {
    widget.recipeService.deleteRecipe(widget.recipe);
    Navigator.pop(context);
  }

  void askDelete() {
    String message = 'Delete ${widget.recipe.name}?';
    if (widget.recipeService.isUsedInPlan(widget.recipe)) {
      message = '${widget.recipe.name} is in your meal plan. Its planned meals will be removed too. Delete it?';
    }

    showDialog(
      context: context,
      builder: (context) => ConfirmDialog(
        title: 'Delete recipe',
        message: message,
        confirmLabel: 'Delete',
        onConfirm: delete,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Recipe recipe = widget.recipe;
    String servingsText = recipe.servings == 1 ? '1 serving' : '${recipe.servings} servings';
    String ownerText = recipe.isStarter ? 'Starter · read-only' : 'Mine';

    List<Widget> actions = [];
    if (!recipe.isStarter) {
      ButtonStyle white = TextButton.styleFrom(foregroundColor: Colors.white);
      actions.add(TextButton(style: white, onPressed: edit, child: const Text('Edit')));
      actions.add(TextButton(style: white, onPressed: askDelete, child: const Text('Delete')));
    }

    List<Widget> children = [];

    children.add(const ImagePlaceholder(height: 140));
    children.add(const SizedBox(height: 8));
    children.add(Row(
      children: [
        Expanded(child: Text('${mealTypeText(recipe.mealType)} · $servingsText', style: AppTheme.subtle)),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
          decoration: BoxDecoration(
            border: Border.all(color: AppTheme.primary),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(ownerText, style: const TextStyle(fontSize: 11, color: AppTheme.primary)),
        ),
      ],
    ));

    children.add(const FieldLabel('Ingredients'));
    for (Ingredient ingredient in recipe.ingredients.keys) {
      children.add(IngredientRow(name: ingredient.name, amount: quantityText(recipe.ingredients[ingredient]!, ingredient.unit)));
    }

    children.add(const FieldLabel('Steps'));
    if (recipe.steps.isEmpty) {
      children.add(const Padding(
        padding: EdgeInsets.symmetric(horizontal: 8),
        child: Text('No steps', style: AppTheme.subtle),
      ));
    }
    for (int i = 0; i < recipe.steps.length; i++) {
      children.add(StepTile(number: i + 1, text: recipe.steps[i]));
    }

    return Scaffold(
      appBar: AppBar(title: Text(recipe.name), actions: actions),
      body: ListView(padding: const EdgeInsets.all(16), children: children),
    );
  }
}
