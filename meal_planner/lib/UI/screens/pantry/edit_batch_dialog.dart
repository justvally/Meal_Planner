import 'package:flutter/material.dart';

class EditBatchDialog extends StatelessWidget {
  final TextEditingController quantityController;
  final String unitName;
  final String? error;
  final VoidCallback onSave;
  final VoidCallback onCancel;

  const EditBatchDialog({
    super.key,
    required this.quantityController,
    required this.unitName,
    required this.error,
    required this.onSave,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit batch', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      content: TextField(
        controller: quantityController,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: 'Quantity',
          suffixText: unitName,
          errorText: error,
        ),
      ),
      actionsAlignment: MainAxisAlignment.spaceBetween,
      actions: [
        OutlinedButton(onPressed: onCancel, child: const Text('Cancel')),
        FilledButton(onPressed: onSave, child: const Text('Save')),
      ],
    );
  }
}
