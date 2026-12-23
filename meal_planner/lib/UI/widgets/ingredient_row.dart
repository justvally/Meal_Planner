import 'package:flutter/material.dart';

class IngredientRow extends StatelessWidget {
  final String name;
  final String amount;

  const IngredientRow({
    super.key,
    required this.name,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          Expanded(child: Text(name)),
          Text(amount, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }
}
