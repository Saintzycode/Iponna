/// What kind of wallet an account is, so it can carry the right icon.
enum WalletType { bank, ewallet, cash }

class Account {
  const Account({
    required this.id,
    required this.name,
    required this.balance,
    this.type = WalletType.cash,
  });

  final String id;
  final String name;
  final double balance;
  final WalletType type;

  Account copyWith({String? name, double? balance, WalletType? type}) =>
      Account(
        id: id,
        name: name ?? this.name,
        balance: balance ?? this.balance,
        type: type ?? this.type,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'balance': balance,
        'type': type.name,
      };

  factory Account.fromJson(Map<String, dynamic> json) => Account(
        id: json['id'] as String,
        name: json['name'] as String,
        balance: (json['balance'] as num).toDouble(),
        type: WalletType.values.asNameMap()[json['type']] ?? WalletType.cash,
      );
}
