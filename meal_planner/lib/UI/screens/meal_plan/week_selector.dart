import 'package:flutter/material.dart';

class WeekSelector extends StatelessWidget {
  final DateTime weekStart;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const WeekSelector({
    super.key,
    required this.weekStart,
    required this.onPrevious,
    required this.onNext,
  });

  String getRange() {
    List<String> months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    DateTime end = DateTime(weekStart.year, weekStart.month, weekStart.day + 6);
    if (end.month == weekStart.month) {
      return '${weekStart.day} – ${end.day} ${months[end.month - 1]}';
    }
    return '${weekStart.day} ${months[weekStart.month - 1]} – ${end.day} ${months[end.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(icon: const Icon(Icons.chevron_left), tooltip: 'Previous week', onPressed: onPrevious),
        Expanded(
          child: Text(
            getRange(),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        IconButton(icon: const Icon(Icons.chevron_right), tooltip: 'Next week', onPressed: onNext),
      ],
    );
  }
}
