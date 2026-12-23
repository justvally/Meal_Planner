import 'package:flutter/material.dart';

import '../../../model/ingredient.dart';
import '../../../model/pantry_batch.dart';
import '../../../service/pantry_service.dart';
import '../../app_theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/field_label.dart';
import 'add_batch_screen.dart';
import 'pantry_format.dart';
import 'batch_tile.dart';
import 'edit_batch_dialog.dart';

class IngredientDetailScreen extends StatefulWidget {
  final PantryService service;
  final Ingredient ingredient;

  const IngredientDetailScreen({super.key, required this.service, required this.ingredient});

  @override
  State<IngredientDetailScreen> createState() => _IngredientDetailScreenState();
}

class _IngredientDetailScreenState extends State<IngredientDetailScreen> {
  final TextEditingController editController = TextEditingController();
  PantryBatch? editingBatch;
  String? editError;

  @override
  void dispose() {
    editController.dispose();
    super.dispose();
  }

  void addBatch() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddBatchScreen(service: widget.service, initialIngredient: widget.ingredient),
      ),
    );
    setState(() {});
  }

  void editBatch(PantryBatch batch) {
    editingBatch = batch;
    editController.text = numberText(batch.quantity);
    editError = null;
    showEditBatch();
  }

  void showEditBatch() {
    showDialog(
      context: context,
      builder: (context) => EditBatchDialog(
        quantityController: editController,
        unitName: widget.ingredient.unit.name,
        error: editError,
        onSave: saveBatch,
        onCancel: closePopup,
      ),
    );
  }

  void closePopup() {
    Navigator.pop(context);
  }

  void showEditError(String message) {
    editError = message;
    closePopup();
    showEditBatch();
  }

  void saveBatch() {
    double? quantity = double.tryParse(editController.text);
    if (quantity == null) {
      showEditError('Enter a number');
      return;
    }
    if (quantity <= 0) {
      showEditError('Quantity must be more than 0');
      return;
    }

    widget.service.updateBatch(editingBatch!.id, quantity);
    closePopup();
    setState(() {});
  }

  void removeBatch(PantryBatch batch) {
    widget.service.removeBatch(batch.id);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    List<PantryBatch> batches = [];
    for (PantryBatch batch in widget.service.pantry.batches) {
      if (batch.ingredient.id == widget.ingredient.id) {
        batches.add(batch);
      }
    }

    double total = 0;
    for (PantryBatch batch in batches) {
      total += batch.quantity;
    }

    List<Widget> children = [];

    children.add(Text(
      'Total: ${quantityText(total, widget.ingredient.unit)}',
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    ));
    children.add(const FieldLabel('Batches'));

    if (batches.isEmpty) {
      children.add(const Padding(
        padding: EdgeInsets.only(top: 8),
        child: Text('No batches yet', style: AppTheme.subtle),
      ));
    }

    int number = 1;
    for (PantryBatch batch in batches) {
      children.add(BatchTile(
        name: 'Batch $number',
        batch: batch,
        onEdit: () {
          editBatch(batch);
        },
        onRemove: () {
          removeBatch(batch);
        },
      ));
      number++;
    }

    return Scaffold(
      appBar: AppBar(title: Text(widget.ingredient.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: children,
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: AppButton(label: '+ Add batch', onPressed: addBatch),
        ),
      ),
    );
  }
}
