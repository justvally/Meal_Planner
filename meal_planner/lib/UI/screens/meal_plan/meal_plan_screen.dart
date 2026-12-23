import 'package:flutter/material.dart';

import '../../../model/meal_type.dart';
import '../../../model/planned_meal.dart';
import '../../../service/cooking_service.dart';
import '../../../service/meal_plan_service.dart';
import '../../../service/recipe_service.dart';
import '../../widgets/app_button.dart';
import '../meal_detail/meal_detail_screen.dart';
import 'add_meal_screen.dart';
import 'day_section.dart';
import 'meal_slot_section.dart';
import 'planned_meal_tile.dart';
import 'week_selector.dart';

class MealPlanScreen extends StatefulWidget {
  final MealPlanService mealPlanService;
  final CookingService cookingService;
  final RecipeService recipeService;

  final DateTime? today;

  const MealPlanScreen({
    super.key,
    required this.mealPlanService,
    required this.cookingService,
    required this.recipeService,
    this.today,
  });

  @override
  State<MealPlanScreen> createState() => _MealPlanScreenState();
}

class _MealPlanScreenState extends State<MealPlanScreen> {
  DateTime weekStart = DateTime.now();

  DateTime getToday() {
    DateTime now = widget.today != null ? widget.today! : DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void initState() {
    super.initState();
    weekStart = mondayOf(getToday());
  }

  DateTime mondayOf(DateTime date) {
    return DateTime(date.year, date.month, date.day - (date.weekday - 1));
  }

  void previousWeek() {
    setState(() {
      weekStart = DateTime(weekStart.year, weekStart.month, weekStart.day - 7);
    });
  }

  void nextWeek() {
    setState(() {
      weekStart = DateTime(weekStart.year, weekStart.month, weekStart.day + 7);
    });
  }

  void openMeal(PlannedMeal meal) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MealDetailScreen(
          meal: meal,
          mealPlan: widget.mealPlanService.mealPlan,
          cookingService: widget.cookingService,
          today: widget.today,
        ),
      ),
    );
    setState(() {});
  }

  void openPlanMeal() async {
    List<PlannedMeal> meals = widget.mealPlanService.mealPlan.meals;
    int countBefore = meals.length;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddMealScreen(
          mealPlanService: widget.mealPlanService,
          recipeService: widget.recipeService,
          pantryService: widget.cookingService.pantryService,
          today: widget.today,
        ),
      ),
    );
    setState(() {
      if (meals.length > countBefore) {
        weekStart = mondayOf(meals.last.date);
      }
    });
  }

  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Widget buildDay(DateTime date, List<PlannedMeal> weekMeals) {
    List<PlannedMeal> allMeals = widget.mealPlanService.mealPlan.meals;
    List<Widget> slotSections = [];

    for (MealType slot in MealType.values) {
      List<Widget> tiles = [];
      for (PlannedMeal meal in weekMeals) {
        if (meal.slot == slot && isSameDay(meal.date, date)) {
          tiles.add(PlannedMealTile(
            meal: meal,
            status: widget.cookingService.statusOf(meal, allMeals, getToday()),
            onTap: () {
              openMeal(meal);
            },
          ));
        }
      }
      if (tiles.isNotEmpty) {
        slotSections.add(MealSlotSection(slot: slot, tiles: tiles));
      }
    }

    return DaySection(date: date, slots: slotSections);
  }

  @override
  Widget build(BuildContext context) {
    List<PlannedMeal> weekMeals = widget.mealPlanService.mealsForWeek(weekStart);

    List<Widget> children = [];
    children.add(WeekSelector(weekStart: weekStart, onPrevious: previousWeek, onNext: nextWeek));

    children.add(AppButton(label: '+ Add meal', width: 220, onPressed: openPlanMeal));

    for (int i = 0; i < 7; i++) {
      DateTime day = DateTime(weekStart.year, weekStart.month, weekStart.day + i);
      children.add(buildDay(day, weekMeals));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Meal Plan')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: children,
      ),
    );
  }
}
