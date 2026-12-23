import 'package:flutter/material.dart';

import '../../model/meal_type.dart';
import '../meal_type_text.dart';
import 'choice_box.dart';

class MealTypeSelector extends StatelessWidget {
  final MealType selectedType;
  final void Function(MealType type) onChanged;

  const MealTypeSelector({super.key, required this.selectedType, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    List<Widget> boxes = [];
    for (MealType type in MealType.values) {
      boxes.add(ChoiceBox(
        text: mealTypeText(type),
        isSelected: type == selectedType,
        onTap: () {
          onChanged(type);
        },
      ));
    }
    return Wrap(runSpacing: 6, children: boxes);
  }
}
