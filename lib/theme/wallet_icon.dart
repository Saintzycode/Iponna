import 'package:material_ui/material_ui.dart';

import '../models/account.dart';

extension WalletTypeLook on WalletType {
  IconData get icon => switch (this) {
        WalletType.bank => Icons.account_balance_outlined,
        WalletType.ewallet => Icons.phone_android_rounded,
        WalletType.cash => Icons.payments_outlined,
      };

  String get label => switch (this) {
        WalletType.bank => 'Bank',
        WalletType.ewallet => 'E-wallet',
        WalletType.cash => 'Cash',
      };
}
