import 'package:flutter/material.dart';

import '../../../model/ingredient.dart';
import '../../../model/pantry_batch.dart';
import '../../app_theme.dart';
import 'pantry_format.dart';

class IngredientCard extends StatelessWidget {
  final Ingredient ingredient;
  final List<PantryBatch> batches;
  final VoidCallback onTap;

  const IngredientCard({
    super.key,
    required this.ingredient,
    required this.batches,
    required this.onTap,
  });

  double getTotal() {
    double total = 0;
    for (PantryBatch batch in batches) {
      total += batch.quantity;
    }
    return total;
  }

  DateTime? getSoonestExpiry() {
    DateTime? soonest;
    for (PantryBatch batch in batches) {
      if (batch.expiryDate == null) {
        continue;
      }
      if (soonest == null || batch.expiryDate!.isBefore(soonest)) {
        soonest = batch.expiryDate;
      }
    }
    return soonest;
  }

  Color getExpiryColor(DateTime expiry) {
    int days = daysFromToday(expiry);
    if (days < 0) {
      return AppTheme.missing;
    }
    if (days <= 3) {
      return AppTheme.warning;
    }
    return AppTheme.primary;
  }

  @override
  Widget build(BuildContext context) {
    DateTime? expiry = getSoonestExpiry();
    String batchText = batches.length == 1 ? '1 batch' : '${batches.length} batches';

    Widget expiryLabel = const SizedBox();
    if (expiry != null) {
      Color color = getExpiryColor(expiry);
      expiryLabel = Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          daysLeft(expiry),
          style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.bold),
        ),
      );
    }

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: AppTheme.selected, borderRadius: BorderRadius.circular(6)),
                child: const Icon(Icons.shopping_basket, color: AppTheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ingredient.name),
                    Text('${quantityText(getTotal(), ingredient.unit)} · $batchText', style: AppTheme.subtle),
                  ],
                ),
              ),
              expiryLabel,
            ],
          ),
        ),
      ),
    );
  }
}
