import '../../../model/unit.dart';

String numberText(double value) {
  if (value == value.round()) {
    return '${value.round()}';
  }
  return value.toStringAsFixed(1);
}

String quantityText(double value, Unit unit) {
  return '${numberText(value)} ${unit.name}';
}

String shortDate(DateTime date) {
  List<String> months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  String month = months[date.month - 1];

  if (date.year == DateTime.now().year) {
    return '${date.day} $month';
  }
  return '${date.day} $month ${date.year}';
}

int daysFromToday(DateTime date) {
  DateTime now = DateTime.now();
  DateTime today = DateTime(now.year, now.month, now.day);
  return date.difference(today).inDays;
}

String daysLeft(DateTime expiry) {
  int days = daysFromToday(expiry);
  if (days < 0) {
    return 'Expired';
  }
  if (days == 0) {
    return 'Today';
  }
  if (days == 1) {
    return '1 day';
  }
  return '$days days';
}
