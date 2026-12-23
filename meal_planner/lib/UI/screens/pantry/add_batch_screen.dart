import 'package:flutter/material.dart';

import '../../../model/ingredient.dart';
import '../../../model/unit.dart';
import '../../../service/pantry_service.dart';
import '../../app_theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/date_field.dart';
import '../../widgets/field_label.dart';
import 'create_ingredient_dialog.dart';

class AddBatchScreen extends StatefulWidget {
  final PantryService service;
  final Ingredient? initialIngredient;

  const AddBatchScreen({super.key, required this.service, this.initialIngredient});

  @override
  State<AddBatchScreen> createState() => _AddBatchScreenState();
}

class _AddBatchScreenState extends State<AddBatchScreen> {
  final TextEditingController ingredientController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();
  Ingredient? ingredient;
  DateTime? expiryDate;
  String? ingredientError;
  String? quantityError;
  String? error;

  final TextEditingController newNameController = TextEditingController();
  Unit newUnit = Unit.pcs;
  String? newIngredientError;

  @override
  void initState() {
    super.initState();
    ingredient = widget.initialIngredient;
    if (ingredient != null) {
      ingredientController.text = ingredient!.name;
    }
  }

  @override
  void dispose() {
    ingredientController.dispose();
    quantityController.dispose();
    newNameController.dispose();
    super.dispose();
  }

  void openCreateIngredient() {
    newNameController.clear();
    newUnit = Unit.pcs;
    newIngredientError = null;
    showCreateIngredient();
  }

  void showCreateIngredient() {
    showDialog(
      context: context,
      builder: (context) => CreateIngredientDialog(
        nameController: newNameController,
        selectedUnit: newUnit,
        error: newIngredientError,
        onUnitTap: chooseUnit,
        onCreate: createIngredient,
        onCancel: closePopup,
      ),
    );
  }

  void redrawCreateIngredient() {
    closePopup();
    showCreateIngredient();
  }

  void closePopup() {
    Navigator.pop(context);
  }

  void chooseUnit(Unit unit) {
    newUnit = unit;
    redrawCreateIngredient();
  }

  void createIngredient() {
    if (newNameController.text.trim().isEmpty) {
      newIngredientError = 'Ingredient name cannot be empty';
      redrawCreateIngredient();
      return;
    }

    try {
      Ingredient created = widget.service.createIngredient(newNameController.text, newUnit);
      closePopup();
      setState(() {
        ingredient = created;
        ingredientController.text = created.name;
      });
    } catch (e) {
      newIngredientError = 'Name already exists';
      redrawCreateIngredient();
    }
  }

  void save() {
    double? quantity = double.tryParse(quantityController.text);

    if (ingredient != null && ingredientController.text != ingredient!.name) {
      ingredient = null;
    }

    setState(() {
      ingredientError = ingredient == null ? 'Choose an ingredient' : null;
      quantityError = quantity == null || quantity <= 0 ? 'Quantity must be greater than 0' : null;
      error = null;
    });
    if (ingredient == null || quantity == null || quantity <= 0) {
      return;
    }

    if (expiryDate != null) {
      DateTime now = DateTime.now();
      DateTime today = DateTime(now.year, now.month, now.day);
      if (expiryDate!.isBefore(today)) {
        showDialog(
          context: context,
          builder: (context) => ConfirmDialog(
            title: 'Already expired',
            message: 'This item expired before today. Save it anyway?',
            onConfirm: () {
              addBatch(quantity, true);
            },
          ),
        );
        return;
      }
    }

    addBatch(quantity, false);
  }

  void addBatch(double quantity, bool confirmExpired) {
    try {
      widget.service.addBatch(
        ingredient: ingredient!,
        quantity: quantity,
        expiryDate: expiryDate,
        confirmExpired: confirmExpired,
      );
      Navigator.pop(context);
    } catch (e) {
      setState(() {
        error = 'This batch could not be saved';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    String unitText = ingredient != null ? ingredient!.unit.name : '';
    String errorText = error != null ? error! : '';

    List<DropdownMenuEntry<Ingredient>> menuEntries = [];
    for (Ingredient item in widget.service.pantry.ingredients) {
      menuEntries.add(DropdownMenuEntry(value: item, label: item.name));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Add Ingredient')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const FieldLabel('Ingredient'),
          DropdownMenu<Ingredient>(
            controller: ingredientController,
            dropdownMenuEntries: menuEntries,
            enableFilter: true,
            requestFocusOnTap: true,
            expandedInsets: EdgeInsets.zero,
            menuHeight: 300,
            hintText: 'Search ingredient',
            errorText: ingredientError,
            inputDecorationTheme: Theme.of(context).inputDecorationTheme,
            onSelected: (Ingredient? chosen) {
              setState(() {
                ingredient = chosen;
              });
            },
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: InkWell(
              onTap: openCreateIngredient,
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  '+ Create new ingredient',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, decoration: TextDecoration.underline),
                ),
              ),
            ),
          ),

          const FieldLabel('Quantity'),
          TextField(
            controller: quantityController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(hintText: 'e.g. 5', suffixText: unitText, errorText: quantityError),
          ),

          DateField(
            label: 'Expiry date (optional)',
            value: expiryDate,
            onChanged: (DateTime? date) {
              setState(() {
                expiryDate = date;
              });
            },
          ),

          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(errorText, style: const TextStyle(color: AppTheme.missing, fontSize: 13)),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: AppButton(label: 'Save', onPressed: save, width: 200),
        ),
      ),
    );
  }
}
