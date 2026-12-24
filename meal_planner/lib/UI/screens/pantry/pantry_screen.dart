import 'package:flutter/material.dart';

import '../../../model/ingredient.dart';
import '../../../model/pantry_batch.dart';
import '../../../service/pantry_service.dart';
import '../../app_theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/empty_state.dart';
import 'add_batch_screen.dart';
import 'ingredient_detail_screen.dart';
import 'ingredient_card.dart';

class PantryScreen extends StatefulWidget {
  final PantryService service;

  const PantryScreen({super.key, required this.service});

  @override
  State<PantryScreen> createState() => _PantryScreenState();
}

class _PantryScreenState extends State<PantryScreen> {
  List<PantryBatch> batchesOf(Ingredient ingredient) {
    List<PantryBatch> result = [];
    for (PantryBatch batch in widget.service.pantry.batches) {
      if (batch.ingredient.id == ingredient.id) {
        result.add(batch);
      }
    }
    return result;
  }

  void openAddBatch() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddBatchScreen(service: widget.service)),
    );
    setState(() {});
  }

  void openDetail(Ingredient ingredient) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => IngredientDetailScreen(service: widget.service, ingredient: ingredient),
      ),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> cards = [];
    for (Ingredient ingredient in widget.service.pantry.ingredients) {
      List<PantryBatch> batches = batchesOf(ingredient);
      if (batches.isNotEmpty) {
        cards.add(IngredientCard(
          ingredient: ingredient,
          batches: batches,
          onTap: () {
            openDetail(ingredient);
          },
        ));
      }
    }

    Widget header = Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        'Ingredients (${cards.length})',
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primary),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Pantry')),
      body: cards.isEmpty
          ? const EmptyState(message: 'Your pantry is empty')
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                header,
                Column(children: cards),
              ],
            ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: AppButton(label: '+ Add', onPressed: openAddBatch),
        ),
      ),
    );
  }
}
