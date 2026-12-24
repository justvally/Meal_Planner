import 'package:flutter/material.dart';

import '../../../model/ingredient.dart';
import '../../../model/meal_plan.dart';
import '../../../model/meal_status.dart';
import '../../../model/planned_meal.dart';
import '../../../service/cooking_service.dart';
import '../../app_theme.dart';
import '../../meal_type_text.dart';
import '../../widgets/app_button.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/field_label.dart';
import '../../widgets/image_placeholder.dart';
import '../../widgets/ingredient_row.dart';
import '../../widgets/status_badge.dart';
import '../pantry/pantry_format.dart';

class MealDetailScreen extends StatefulWidget {
  final PlannedMeal meal;
  final MealPlan mealPlan;
  final CookingService cookingService;

  final DateTime? today;

  const MealDetailScreen({
    super.key,
    required this.meal,
    required this.mealPlan,
    required this.cookingService,
    this.today,
  });

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  DateTime getToday() {
    return widget.today != null ? widget.today! : DateTime.now();
  }

  String getTitle() {
    List<String> weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    List<String> months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

    DateTime date = widget.meal.date;
    String weekday = weekdays[date.weekday - 1];
    String month = months[date.month - 1];

    String slot = mealTypeText(widget.meal.slot);

    return '$weekday ${date.day} $month · $slot';
  }

  void cook() {
    String message;
    try {
      widget.cookingService.markAsCooked(widget.meal, getToday());
      message = 'Meal cooked. Ingredients were taken from the pantry.';
    } catch (e) {
      message = 'This meal cannot be cooked';
    }

    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void markAsCooked() {
    Map<Ingredient, double> missing = widget.cookingService.missingNow(widget.meal, getToday());
    if (missing.isEmpty) {
      cook();
      return;
    }

    String message = '';
    for (Ingredient ingredient in missing.keys) {
      String amount = quantityText(missing[ingredient]!, ingredient.unit);
      message += '${ingredient.name}: $amount missing\n';
    }
    message += 'Cook anyway?';

    showDialog(
      context: context,
      builder: (context) => ConfirmDialog(
        title: 'Not enough stock',
        message: message,
        confirmLabel: 'Cook anyway',
        onConfirm: cook,
      ),
    );
  }

  void remove() {
    widget.mealPlan.meals.remove(widget.meal);
    Navigator.pop(context);
  }

  void removeFromPlan() {
    showDialog(
      context: context,
      builder: (context) => ConfirmDialog(
        title: 'Remove meal',
        message: 'Remove ${widget.meal.recipe.name} from the plan?',
        confirmLabel: 'Remove',
        onConfirm: remove,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    PlannedMeal meal = widget.meal;
    DateTime today = getToday();

    bool isFuture = widget.cookingService.isFuture(meal, today);
    Map<Ingredient, double> missing = widget.cookingService.missingFor(meal, widget.mealPlan.meals, today);
    MealStatus status = widget.cookingService.statusOf(meal, widget.mealPlan.meals, today);

    String servingsText = meal.servings == 1 ? '1 serving' : '${meal.servings} servings';

    List<Widget> children = [];

    children.add(const ImagePlaceholder(height: 110));
    children.add(const SizedBox(height: 12));
    children.add(Text(meal.recipe.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)));
    children.add(Row(
      children: [
        Expanded(child: Text(servingsText, style: AppTheme.subtle)),
        StatusBadge(status: status),
      ],
    ));

    if (missing.isNotEmpty) {
      children.add(const FieldLabel('Missing ingredients'));
      for (Ingredient ingredient in missing.keys) {
        children.add(Card(
          child: IngredientRow(name: ingredient.name, amount: quantityText(missing[ingredient]!, ingredient.unit)),
        ));
      }
    }

    if (isFuture && !meal.isCooked) {
      children.add(const Padding(
        padding: EdgeInsets.only(top: 16),
        child: Text(
          'This meal cannot be cooked yet',
          style: TextStyle(fontStyle: FontStyle.italic, color: AppTheme.labelGrey),
        ),
      ));
    }

    children.add(const FieldLabel('Ingredients'));
    Map<Ingredient, double> needed = widget.cookingService.neededFor(meal);
    for (Ingredient ingredient in needed.keys) {
      children.add(IngredientRow(name: ingredient.name, amount: quantityText(needed[ingredient]!, ingredient.unit)));
    }

    bool canCook = !isFuture && !meal.isCooked;
    VoidCallback? onCook = canCook ? markAsCooked : null;

    return Scaffold(
      appBar: AppBar(title: Text(getTitle())),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: children,
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppButton(label: 'Mark as cooked', width: 220, onPressed: onCook),
              const SizedBox(height: 8),
              AppButton(label: 'Remove from plan', width: 220, onPressed: removeFromPlan, isOutlined: true),
            ],
          ),
        ),
      ),
    );
  }
}
