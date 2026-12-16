import 'package:flutter_test/flutter_test.dart';
import 'package:iponna/core/money.dart';

void main() {
  group('formatPeso', () {
    test('groups thousands', () {
      expect(formatPeso(48250), '₱48,250');
    });

    test('handles millions', () {
      expect(formatPeso(1234567), '₱1,234,567');
    });

    test('shows centavos when present', () {
      expect(formatPeso(185.5), '₱185.50');
    });

    test('marks negative amounts', () {
      expect(formatPeso(-1240), '−₱1,240');
    });

    test('rounds to the nearest centavo', () {
      expect(formatPeso(0.999), '₱1');
    });
  });
}
