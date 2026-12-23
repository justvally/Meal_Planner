import 'package:flutter/material.dart';

class StepTile extends StatelessWidget {
  final int number;
  final String text;

  const StepTile({super.key, required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 24, child: Text('$number.', style: const TextStyle(fontWeight: FontWeight.bold))),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
