import 'package:flutter/material.dart';

import '../../app_theme.dart';

class DaySection extends StatelessWidget {
  final DateTime date;
  final List<Widget> slots;

  const DaySection({super.key, required this.date, required this.slots});

  @override
  Widget build(BuildContext context) {
    List<String> weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    List<String> months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    String title = '${weekdays[date.weekday - 1]} ${date.day} ${months[date.month - 1]}';

    List<Widget> children = [];
    children.add(Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)));

    if (slots.isEmpty) {
      children.add(const Padding(
        padding: EdgeInsets.only(top: 2),
        child: Text(
          'No meals planned',
          style: TextStyle(fontSize: 11, color: AppTheme.labelGrey, fontStyle: FontStyle.italic),
        ),
      ));
    } else {
      children.addAll(slots);
    }

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }
}
