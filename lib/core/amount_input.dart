import 'money.dart';

/// Holds the raw digits typed on an amount keypad and formats them for display.
class AmountInput {
  String _raw = '';

  String get raw => _raw;

  double get value => _raw.isEmpty ? 0 : double.tryParse(_raw) ?? 0;

  String get display {
    if (_raw.isEmpty) return '₱0';
    final parts = _raw.split('.');
    final whole = groupThousands(parts.first);
    return parts.length > 1 ? '₱$whole.${parts[1]}' : '₱$whole';
  }

  /// Applies one key press. Returns false when the press is ignored.
  bool press(String key) {
    if (key == 'del') {
      if (_raw.isEmpty) return false;
      _raw = _raw.substring(0, _raw.length - 1);
      return true;
    }
    if (key == '.') {
      if (_raw.isEmpty) {
        _raw = '0.';
        return true;
      }
      if (_raw.contains('.')) return false;
      _raw += '.';
      return true;
    }
    if (_raw.contains('.') && _raw.split('.')[1].length >= 2) return false;
    if (_raw.replaceAll('.', '').length >= 7) return false;
    _raw += key;
    return true;
  }
}
