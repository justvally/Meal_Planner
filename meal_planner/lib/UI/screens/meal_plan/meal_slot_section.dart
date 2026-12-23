import 'package:flutter/material.dart';

import '../../../model/meal_type.dart';
import '../../app_theme.dart';
import '../../meal_type_text.dart';

class MealSlotSection extends StatelessWidget {
  final MealType slot;
  final List<Widget> tiles;

  const MealSlotSection({super.key, required this.slot, required this.tiles});

  @override
  Widget build(BuildContext context) {
    List<Widget> children = [];
    children.add(Padding(
      padding: const EdgeInsets.only(top: 2, bottom: 2),
      child: Text(mealTypeText(slot), style: const TextStyle(fontSize: 11, color: AppTheme.labelGrey)),
    ));
    children.addAll(tiles);

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: children);
  }
}
