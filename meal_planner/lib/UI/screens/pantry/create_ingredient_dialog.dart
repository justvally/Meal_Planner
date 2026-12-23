import 'package:flutter/material.dart';

import '../../../model/unit.dart';
import '../../app_theme.dart';
import '../../widgets/field_label.dart';

class CreateIngredientDialog extends StatelessWidget {
  final TextEditingController nameController;
  final Unit selectedUnit;
  final String? error;
  final void Function(Unit unit) onUnitTap;
  final VoidCallback onCreate;
  final VoidCallback onCancel;

  const CreateIngredientDialog({
    super.key,
    required this.nameController,
    required this.selectedUnit,
    required this.error,
    required this.onUnitTap,
    required this.onCreate,
    required this.onCancel,
  });

  Widget buildUnitBox(Unit unit) {
    bool isSelected = unit == selectedUnit;
    Color boxColor = isSelected ? AppTheme.selected : Colors.white;
    Color borderColor = isSelected ? AppTheme.primary : AppTheme.line;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: () {
          onUnitTap(unit);
        },
        child: Container(
          width: 48,
          padding: const EdgeInsets.symmetric(vertical: 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: boxColor,
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(unit.name, style: const TextStyle(fontSize: 13)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> unitBoxes = [];
    for (Unit unit in Unit.values) {
      unitBoxes.add(buildUnitBox(unit));
    }

    return AlertDialog(
      title: const Text('New Ingredient', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const FieldLabel('Name'),
          TextField(
            controller: nameController,
            decoration: InputDecoration(hintText: 'e.g. Garlic', errorText: error),
          ),
          const FieldLabel('Unit'),
          Row(children: unitBoxes),
        ],
      ),
      actionsAlignment: MainAxisAlignment.spaceBetween,
      actions: [
        OutlinedButton(onPressed: onCancel, child: const Text('Cancel')),
        FilledButton(onPressed: onCreate, child: const Text('Create')),
      ],
    );
  }
}
