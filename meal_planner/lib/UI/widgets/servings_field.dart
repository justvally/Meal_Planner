import 'package:flutter/material.dart';

import '../app_theme.dart';

class ServingsField extends StatelessWidget {
  static const int min = 1;
  static const int max = 20;

  final int value;
  final void Function(int servings) onChanged;

  const ServingsField({super.key, required this.value, required this.onChanged});

  Widget buildButton(IconData icon, String tooltip, VoidCallback? onPressed) {
    return SizedBox(
      width: 36,
      height: 36,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          side: const BorderSide(color: AppTheme.line),
        ),
        child: Icon(icon, size: 18, semanticLabel: tooltip),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    VoidCallback? onMinus = value > min ? () => onChanged(value - 1) : null;
    VoidCallback? onPlus = value < max ? () => onChanged(value + 1) : null;

    return Row(
      children: [
        buildButton(Icons.remove, 'Less', onMinus),
        SizedBox(
          width: 44,
          child: Text('$value', textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
        ),
        buildButton(Icons.add, 'More', onPlus),
      ],
    );
  }
}
