import 'package:flutter_test/flutter_test.dart';
import 'package:iponna/core/amount_input.dart';

void main() {
  group('AmountInput', () {
    test('groups digits as they are typed', () {
      final input = AmountInput();
      for (final key in ['1', '2', '3', '4', '5']) {
        input.press(key);
      }
      expect(input.display, '₱12,345');
      expect(input.value, 12345);
    });

    test('keeps at most two decimals', () {
      final input = AmountInput();
      for (final key in ['1', '.', '2', '3', '4']) {
        input.press(key);
      }
      expect(input.display, '₱1.23');
    });

    test('a leading dot becomes zero point', () {
      final input = AmountInput();
      input.press('.');
      expect(input.display, '₱0.');
    });

    test('caps the amount at seven digits', () {
      final input = AmountInput();
      for (final key in ['1', '2', '3', '4', '5', '6', '7', '8']) {
        input.press(key);
      }
      expect(input.raw, '1234567');
    });

    test('deletes the last character', () {
      final input = AmountInput();
      input.press('9');
      input.press('del');
      expect(input.raw, '');
      expect(input.value, 0);
    });
  });
}
