import 'package:flutter/material.dart';

import '../../model/recipe.dart';
import '../app_theme.dart';
import '../meal_type_text.dart';

class RecipeTile extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onTap;
  final bool isSelected;

  const RecipeTile({super.key, required this.recipe, required this.onTap, this.isSelected = false});

  @override
  Widget build(BuildContext context) {
    String servingsText = recipe.servings == 1 ? '1 serving' : '${recipe.servings} servings';

    List<Widget> texts = [];
    texts.add(Text(recipe.name, style: const TextStyle(fontWeight: FontWeight.bold)));
    texts.add(Text('${mealTypeText(recipe.mealType)} · $servingsText', style: AppTheme.subtle));
    if (recipe.isStarter) {
      texts.add(Container(
        margin: const EdgeInsets.only(top: 4),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
        decoration: BoxDecoration(
          border: Border.all(color: AppTheme.primary),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Text('Starter', style: TextStyle(fontSize: 11, color: AppTheme.primary)),
      ));
    }

    Widget check = isSelected
        ? const Icon(Icons.check_circle, color: AppTheme.primary)
        : const SizedBox();

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: isSelected ? AppTheme.primary : AppTheme.line, width: isSelected ? 2 : 1),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 48,
                decoration: BoxDecoration(color: AppTheme.selected, borderRadius: BorderRadius.circular(6)),
                child: const Icon(Icons.restaurant, color: AppTheme.accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: texts),
              ),
              check,
            ],
          ),
        ),
      ),
    );
  }
}
