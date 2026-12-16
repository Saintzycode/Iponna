/// Whether a category belongs to spending or to income.
enum CategoryKind { expense, income }

/// A user-editable category. Transactions and budgets refer to it by [id].
class LedgerCategory {
  const LedgerCategory({
    required this.id,
    required this.label,
    required this.kind,
    required this.icon,
  });

  final String id;
  final String label;
  final CategoryKind kind;

  /// Name of an icon in `theme/category_icon.dart`.
  final String icon;

  bool get isExpense => kind == CategoryKind.expense;

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'kind': kind.name,
        'icon': icon,
      };

  factory LedgerCategory.fromJson(Map<String, dynamic> json) => LedgerCategory(
        id: json['id'] as String,
        label: json['label'] as String,
        kind: CategoryKind.values.asNameMap()[json['kind']] ??
            CategoryKind.expense,
        icon: json['icon'] as String? ?? 'more',
      );

  static const defaults = <LedgerCategory>[
    LedgerCategory(id: 'food', label: 'Dining', kind: CategoryKind.expense, icon: 'cafe'),
    LedgerCategory(id: 'groceries', label: 'Groceries', kind: CategoryKind.expense, icon: 'cart'),
    LedgerCategory(id: 'transport', label: 'Transport', kind: CategoryKind.expense, icon: 'bus'),
    LedgerCategory(id: 'bills', label: 'Bills', kind: CategoryKind.expense, icon: 'bolt'),
    LedgerCategory(id: 'fun', label: 'Fun', kind: CategoryKind.expense, icon: 'smile'),
    LedgerCategory(id: 'other', label: 'Other', kind: CategoryKind.expense, icon: 'more'),
    LedgerCategory(id: 'salary', label: 'Salary', kind: CategoryKind.income, icon: 'payments'),
    LedgerCategory(id: 'allowance', label: 'Allowance', kind: CategoryKind.income, icon: 'wallet'),
    LedgerCategory(id: 'freelance', label: 'Freelance', kind: CategoryKind.income, icon: 'work'),
    LedgerCategory(id: 'gift', label: 'Gift', kind: CategoryKind.income, icon: 'gift'),
    LedgerCategory(id: 'income-other', label: 'Other income', kind: CategoryKind.income, icon: 'more'),
  ];

  /// Shown when a transaction refers to a category that no longer exists.
  static const fallback = LedgerCategory(
    id: 'uncategorized',
    label: 'Uncategorized',
    kind: CategoryKind.expense,
    icon: 'more',
  );
}
