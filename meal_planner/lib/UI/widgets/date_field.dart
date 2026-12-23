import 'package:flutter/material.dart';

import 'field_label.dart';

class DateField extends StatelessWidget {
  final String label;
  final DateTime? value;
  final void Function(DateTime? date) onChanged;

  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  void pickDate(BuildContext context) async {
    DateTime now = DateTime.now();
    DateTime start = value != null ? value! : now;

    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: start,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null) {
      onChanged(picked);
    }
  }

  String formatDate(DateTime date) {
    String day = date.day.toString().padLeft(2, '0');
    String month = date.month.toString().padLeft(2, '0');
    return '$day / $month / ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    Widget text;
    Widget icon;
    if (value == null) {
      text = Text('dd / mm / yyyy', style: TextStyle(color: Theme.of(context).hintColor));
      icon = const Icon(Icons.calendar_today_outlined, size: 20);
    } else {
      text = Text(formatDate(value!));
      icon = IconButton(
        icon: const Icon(Icons.clear, size: 20),
        onPressed: () {
          onChanged(null);
        },
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label),
        InkWell(
          onTap: () {
            pickDate(context);
          },
          child: InputDecorator(
            decoration: InputDecoration(suffixIcon: icon),
            child: text,
          ),
        ),
      ],
    );
  }
}
