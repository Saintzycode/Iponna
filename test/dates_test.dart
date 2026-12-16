import 'package:flutter_test/flutter_test.dart';
import 'package:iponna/core/dates.dart';

void main() {
  test('anchorForMonth clamps to the month end and never the future', () {
    final now = DateTime(2026, 12, 15);
    expect(anchorForMonth(DateTime(2026, 2, 10), now), DateTime(2026, 2, 28));
    expect(anchorForMonth(DateTime(2025, 12, 20), now), DateTime(2025, 12, 31));
    expect(anchorForMonth(DateTime(2026, 12, 1), now), DateTime(2026, 12, 15));
  });

  test('monthLabel and shortDay read naturally', () {
    expect(monthLabel(DateTime(2026, 12, 1)), 'December 2026');
    expect(shortDay(DateTime(2026, 3, 7)), 'Mar 7');
  });
}
