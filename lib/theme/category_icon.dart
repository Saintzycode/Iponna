import 'package:material_ui/material_ui.dart';

/// Icon names a category can use, keyed by the string stored in the ledger.
const categoryIcons = <String, IconData>{
  'cafe': Icons.local_cafe_outlined,
  'cart': Icons.shopping_cart_outlined,
  'bus': Icons.directions_bus_outlined,
  'bolt': Icons.bolt_outlined,
  'smile': Icons.emoji_emotions_outlined,
  'more': Icons.more_horiz_rounded,
  'payments': Icons.payments_outlined,
  'wallet': Icons.account_balance_wallet_outlined,
  'work': Icons.work_outline_rounded,
  'gift': Icons.card_giftcard_outlined,
  'home': Icons.home_outlined,
  'health': Icons.favorite_outline_rounded,
  'school': Icons.school_outlined,
  'phone': Icons.phone_android_rounded,
  'savings': Icons.savings_outlined,
  'receipt': Icons.receipt_long_outlined,
};

IconData categoryIcon(String name) =>
    categoryIcons[name] ?? Icons.more_horiz_rounded;
