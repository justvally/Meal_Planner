import '../model/ingredient.dart';
import '../model/pantry.dart';
import '../model/pantry_batch.dart';
import '../model/unit.dart';

class PantryService {
  final Pantry pantry;
  int _nextId = 1;
  PantryService(this.pantry);

  Ingredient createIngredient(String name, Unit unit) {
    if (name.trim().isEmpty) {
      throw Exception('Ingredient name cannot be empty');
    }

    for (Ingredient ingredient in pantry.ingredients) {
      if (name.trim().toLowerCase() == ingredient.name.toLowerCase()) {
        throw Exception('Name already exists');
      }
    }

    Ingredient newIngredient = Ingredient(
      id: 'ing$_nextId',
      name: name.trim(),
      unit: unit,
    );
    _nextId++;
    pantry.ingredients.add(newIngredient);
    return newIngredient;
  }

  Ingredient? findIngredient(String name) {
    for (Ingredient ingredient in pantry.ingredients) {
      if (name.trim().toLowerCase() == ingredient.name.toLowerCase()) {
        return ingredient;
      }
    }
    return null;
  }

  PantryBatch addBatch({
    required Ingredient ingredient,
    required double quantity,
    DateTime? expiryDate,
    bool confirmExpired = false,
  }) {
    if (quantity <= 0) {
      throw Exception('Quantity must be more than 0');
    }

    if (!pantry.ingredients.contains(ingredient)) {
      throw Exception('Ingredient is not in the pantry');
    }

    if (expiryDate != null) {
      expiryDate = DateTime(expiryDate.year, expiryDate.month, expiryDate.day);

      DateTime now = DateTime.now();
      DateTime today = DateTime(now.year, now.month, now.day);
      if (expiryDate.isBefore(today) && !confirmExpired) {
        throw Exception('This batch has already expired');
      }
    }

    for (PantryBatch batch in pantry.batches) {
      if (batch.ingredient.id == ingredient.id &&
          batch.expiryDate == expiryDate) {
        batch.quantity += quantity;
        return batch;
      }
    }

    PantryBatch newBatch = PantryBatch(
      id: 'batch$_nextId',
      ingredient: ingredient,
      quantity: quantity,
      expiryDate: expiryDate,
      addedDate: DateTime.now(),
    );
    _nextId++;
    pantry.batches.add(newBatch);
    return newBatch;
  }

  PantryBatch updateBatch(String batchId, double newQuantity) {
    if (newQuantity <= 0) {
      throw Exception('Quantity must be more than 0');
    }

    for (PantryBatch batch in pantry.batches) {
      if (batch.id == batchId) {
        batch.quantity = newQuantity;
        return batch;
      }
    }
    throw Exception('Batch not found');
  }

  void removeBatch(String batchId) {
    PantryBatch? found;
    for (PantryBatch batch in pantry.batches) {
      if (batch.id == batchId) {
        found = batch;
      }
    }

    if (found == null) {
      throw Exception('Batch not found');
    }
    pantry.batches.remove(found);
  }

  double deduct(Ingredient ingredient, double amount, {DateTime? today}) {
    if (amount <= 0) {
      throw Exception('Amount must be more than 0');
    }

    DateTime day = today != null ? today : DateTime.now();

    List<PantryBatch> batches = [];
    for (PantryBatch batch in pantry.batches) {
      if (batch.ingredient.id == ingredient.id && !isExpired(batch, day)) {
        batches.add(batch);
      }
    }

    batches.sort(compareByExpiry);

    double remaining = amount;
    for (PantryBatch batch in batches) {
      if (remaining <= 0) {
        break;
      }

      if (batch.quantity <= remaining) {
        remaining -= batch.quantity;
        batch.quantity = 0;
        pantry.batches.remove(batch);
      } else {
        batch.quantity -= remaining;
        remaining = 0;
      }
    }
    return remaining;
  }

  bool isExpired(PantryBatch batch, DateTime day) {
    if (batch.expiryDate == null) {
      return false;
    }
    DateTime onlyDay = DateTime(day.year, day.month, day.day);
    return batch.expiryDate!.isBefore(onlyDay);
  }

  int compareByExpiry(PantryBatch a, PantryBatch b) {
    if (a.expiryDate == null && b.expiryDate == null) {
      return 0;
    }
    if (a.expiryDate == null) {
      return 1;
    }
    if (b.expiryDate == null) {
      return -1;
    }
    return a.expiryDate!.compareTo(b.expiryDate!);
  }
}
