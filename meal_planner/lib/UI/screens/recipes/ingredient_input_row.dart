import 'package:flutter/material.dart';

import '../../../model/ingredient.dart';

class IngredientInputRow extends StatelessWidget {
  final List<Ingredient> choices;
  final Ingredient? selected;
  final TextEditingController ingredientController;
  final TextEditingController quantityController;
  final void Function(Ingredient? ingredient) onIngredientChanged;
  final VoidCallback onRemove;

  const IngredientInputRow({
    super.key,
    required this.choices,
    required this.selected,
    required this.ingredientController,
    required this.quantityController,
    required this.onIngredientChanged,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    List<DropdownMenuEntry<Ingredient>> menuEntries = [];
    for (Ingredient item in choices) {
      menuEntries.add(DropdownMenuEntry(value: item, label: item.name));
    }

    String unitText = selected != null ? selected!.unit.name : '';

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: DropdownMenu<Ingredient>(
              controller: ingredientController,
              dropdownMenuEntries: menuEntries,
              enableFilter: true,
              requestFocusOnTap: true,
              expandedInsets: EdgeInsets.zero,
              menuHeight: 300,
              hintText: 'Search',
              inputDecorationTheme: Theme.of(context).inputDecorationTheme,
              onSelected: onIngredientChanged,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: TextField(
              controller: quantityController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(hintText: 'Qty', suffixText: unitText),
            ),
          ),
          IconButton(icon: const Icon(Icons.close, size: 18), tooltip: 'Remove ingredient', onPressed: onRemove),
        ],
      ),
    );
  }
}
