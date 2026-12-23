import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/model/ingredient.dart';
import 'package:meal_planner/model/pantry.dart';
import 'package:meal_planner/model/unit.dart';
import 'package:meal_planner/service/pantry_service.dart';

void main() {
  late Pantry pantry;
  late PantryService service;
  late Ingredient carrot;

  DateTime now = DateTime.now();
  DateTime today = DateTime(now.year, now.month, now.day);
  DateTime yesterday = DateTime(now.year, now.month, now.day - 1);

  DateTime nov15 = DateTime(now.year + 1, 11, 15);
  DateTime nov19 = DateTime(now.year + 1, 11, 19);
  DateTime nov20 = DateTime(now.year + 1, 11, 20);

  setUp(() {
    pantry = Pantry();
    service = PantryService(pantry);
    carrot = service.createIngredient('Carrot', Unit.pcs);
  });

  test('Pantry 1: adding 5 carrots expiring 20 Nov to an empty pantry', () {
    service.addBatch(ingredient: carrot, quantity: 5, expiryDate: nov20);

    expect(pantry.batches.length, 1);
    expect(pantry.batches[0].quantity, 5);
    expect(pantry.batches[0].expiryDate, nov20);
  });

  test('Pantry 2: adding 3 more with the same expiry date makes one batch of 8', () {
    service.addBatch(ingredient: carrot, quantity: 5, expiryDate: nov20);
    service.addBatch(ingredient: carrot, quantity: 3, expiryDate: nov20);

    expect(pantry.batches.length, 1);
    expect(pantry.batches[0].quantity, 8);
  });

  test('Pantry 3: a quantity of 0 or less is rejected', () {
    expect(() => service.addBatch(ingredient: carrot, quantity: 0), throwsException);
    expect(() => service.addBatch(ingredient: carrot, quantity: -3), throwsException);

    expect(pantry.batches.length, 0);
  });

  test('Pantry 4: a batch expiring today is accepted, yesterday is rejected', () {
    service.addBatch(ingredient: carrot, quantity: 2, expiryDate: today);

    expect(() => service.addBatch(ingredient: carrot, quantity: 2, expiryDate: yesterday), throwsException);
    expect(pantry.batches.length, 1);
  });

  test('Pantry 5: deducting 3 carrots uses the oldest batch first', () {
    service.addBatch(ingredient: carrot, quantity: 6, expiryDate: nov19);
    service.addBatch(ingredient: carrot, quantity: 2, expiryDate: nov15);

    double missing = service.deduct(carrot, 3);

    expect(missing, 0);
    expect(pantry.batches.length, 1);
    expect(pantry.batches[0].expiryDate, nov19);
    expect(pantry.batches[0].quantity, 5);
  });

  test('Rule 3.5: deducting does not use expired carrots', () {
    service.addBatch(ingredient: carrot, quantity: 4, expiryDate: yesterday, confirmExpired: true);

    double missing = service.deduct(carrot, 3);

    expect(missing, 3);
    expect(pantry.batches[0].quantity, 4);
  });
}
