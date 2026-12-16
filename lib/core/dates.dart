const _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

const _monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// e.g. "Thursday, Dec 10".
String todayLabel([DateTime? now]) {
  final date = now ?? DateTime.now();
  return '${_weekdays[date.weekday - 1]}, ${_months[date.month - 1]} ${date.day}';
}

String currentMonthName([DateTime? now]) =>
    _monthNames[((now ?? DateTime.now()).month) - 1];

/// e.g. "December 2026".
String monthLabel(DateTime date) => '${_monthNames[date.month - 1]} ${date.year}';

/// e.g. "Dec 7".
String shortDay(DateTime date) => '${_months[date.month - 1]} ${date.day}';

/// The latest day inside [month] that is not after [now], so a chosen month
/// never looks into the future.
DateTime anchorForMonth(DateTime month, DateTime now) {
  final end = DateTime(month.year, month.month + 1, 0);
  final today = DateTime(now.year, now.month, now.day);
  return end.isAfter(today) ? today : end;
}

/// "Today", "Yesterday" or "Dec 7".
String relativeDay(DateTime date, [DateTime? now]) {
  final reference = now ?? DateTime.now();
  final today = DateTime(reference.year, reference.month, reference.day);
  final day = DateTime(date.year, date.month, date.day);
  final diff = today.difference(day).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Yesterday';
  return '${_months[date.month - 1]} ${date.day}';
}

int daysLeftInMonth([DateTime? now]) {
  final reference = now ?? DateTime.now();
  return DateTime(reference.year, reference.month + 1, 0).day - reference.day;
}
