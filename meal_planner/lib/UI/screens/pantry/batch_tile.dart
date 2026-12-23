import 'package:flutter/material.dart';

import '../../../model/pantry_batch.dart';
import '../../app_theme.dart';
import 'pantry_format.dart';

class BatchTile extends StatelessWidget {
  final String name;
  final PantryBatch batch;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  const BatchTile({
    super.key,
    required this.name,
    required this.batch,
    required this.onEdit,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    DateTime? expiry = batch.expiryDate;
    String expiryText = 'No expiry date';
    if (expiry != null) {
      String word = daysFromToday(expiry) < 0 ? 'Expired' : 'Expires';
      expiryText = '$word ${shortDate(expiry)}';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.only(left: 10, top: 12, bottom: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(quantityText(batch.quantity, batch.ingredient.unit)),
                  Text(expiryText, style: AppTheme.subtle),
                ],
              ),
            ),
            TextButton(onPressed: onEdit, child: const Text('Edit', style: TextStyle(fontSize: 12))),
            IconButton(icon: const Icon(Icons.close, size: 18), tooltip: 'Remove', onPressed: onRemove),
          ],
        ),
      ),
    );
  }
}
