import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/category.dart';
import '../../state/ledger.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_type.dart';
import '../../theme/category_icon.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_icon_button.dart';
import '../../widgets/entry_sheet.dart';
import '../../widgets/section_header.dart';

/// Manages the expense and income categories used by entries and budgets.
class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ledger = ref.watch(ledgerProvider);
    return Scaffold(
      backgroundColor: AppColors.screen,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Row(
              children: [
                AppIconButton(
                  icon: Icons.close_rounded,
                  label: 'Close',
                  onTap: () => Navigator.of(context).pop(),
                ),
                Expanded(
                  child: Center(
                    child: Text('Categories', style: AppType.section),
                  ),
                ),
                AppIconButton(
                  icon: Icons.add_rounded,
                  label: 'Add category',
                  onTap: () => _addCategory(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _KindSection(
              title: 'Expense',
              categories: ledger.expenseCategories,
              onDelete: (category) => _delete(context, ref, category),
            ),
            const SizedBox(height: 20),
            _KindSection(
              title: 'Income',
              categories: ledger.incomeCategories,
              onDelete: (category) => _delete(context, ref, category),
            ),
            const SizedBox(height: 20),
            Text(
              'Expense categories appear in New expense and Budgets. '
              'Income categories appear in New income.',
              style: AppType.meta,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addCategory(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.screen,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _AddCategorySheet(),
    );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    LedgerCategory category,
  ) async {
    final removal = ref.read(ledgerProvider).categoryRemoval(category.id);
    if (removal == CategoryRemoval.inUse) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: AppColors.card,
          title: const Text('Category in use'),
          content: Text(
            '"${category.label}" is used by a transaction or a budget. '
            'Remove those first, then delete it.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }
    if (removal == CategoryRemoval.lastOfKind) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: AppColors.card,
          title: const Text('Keep one category'),
          content: Text(
            'Iponna needs at least one '
            '${category.isExpense ? 'expense' : 'income'} category.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('Delete category?'),
        content: Text('Remove "${category.label}" from your categories.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      ref.read(ledgerProvider.notifier).deleteCategory(category.id);
    }
  }
}

class _KindSection extends StatelessWidget {
  const _KindSection({
    required this.title,
    required this.categories,
    required this.onDelete,
  });

  final String title;
  final List<LedgerCategory> categories;
  final ValueChanged<LedgerCategory> onDelete;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: title,
          trailing: Text('${categories.length}', style: AppType.meta),
        ),
        const SizedBox(height: 12),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < categories.length; i++) ...[
                if (i > 0)
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.hairline,
                  ),
                _CategoryRow(
                  category: categories[i],
                  onDelete: () => onDelete(categories[i]),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.category, required this.onDelete});

  final LedgerCategory category;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 4, 6),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.raised,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              categoryIcon(category.icon),
              size: 16,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(category.label, style: AppType.rowTitle)),
          IconButton(
            onPressed: onDelete,
            tooltip: 'Delete category',
            iconSize: 16,
            visualDensity: VisualDensity.compact,
            color: AppColors.muted,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
    );
  }
}

class _AddCategorySheet extends ConsumerStatefulWidget {
  const _AddCategorySheet();

  @override
  ConsumerState<_AddCategorySheet> createState() => _AddCategorySheetState();
}

class _AddCategorySheetState extends ConsumerState<_AddCategorySheet> {
  final _name = TextEditingController();
  CategoryKind _kind = CategoryKind.expense;
  String _icon = 'cafe';

  @override
  void initState() {
    super.initState();
    _name.addListener(_refresh);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  bool get _canSave => _name.text.trim().isNotEmpty;

  void _save() {
    if (!_canSave) return;
    ref.read(ledgerProvider.notifier).addCategory(
          label: _name.text.trim(),
          kind: _kind,
          icon: _icon,
        );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EntrySheetHeader(
                title: 'New category',
                onClose: () => Navigator.of(context).pop(),
              ),
              const SizedBox(height: 16),
              AppCard(
                padding: EdgeInsets.zero,
                child: SizedBox(
                  height: 56,
                  child: Row(
                    children: [
                      const SizedBox(width: 16),
                      Icon(
                        categoryIcon(_icon),
                        size: 18,
                        color: AppColors.muted,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          key: const Key('category-name'),
                          controller: _name,
                          autofocus: true,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _save(),
                          style: AppType.rowTitle,
                          cursorColor: AppColors.accent,
                          decoration: InputDecoration(
                            hintText: 'Category name',
                            hintStyle: AppType.rowTitle
                                .copyWith(color: AppColors.muted),
                            border: InputBorder.none,
                            isCollapsed: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text('Used for', style: AppType.meta),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (final kind in CategoryKind.values) ...[
                    if (kind != CategoryKind.values.first)
                      const SizedBox(width: 8),
                    Expanded(
                      child: _KindTile(
                        key: ValueKey('category-kind-${kind.name}'),
                        kind: kind,
                        selected: _kind == kind,
                        onTap: () => setState(() => _kind = kind),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 20),
              Text('Icon', style: AppType.meta),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final entry in categoryIcons.entries)
                    _IconTile(
                      key: ValueKey('category-icon-${entry.key}'),
                      icon: entry.value,
                      selected: _icon == entry.key,
                      onTap: () => setState(() => _icon = entry.key),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              EntrySaveButton(
                label: 'Add category',
                enabled: _canSave,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KindTile extends StatelessWidget {
  const _KindTile({
    super.key,
    required this.kind,
    required this.selected,
    required this.onTap,
  });

  final CategoryKind kind;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isExpense = kind == CategoryKind.expense;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: selected ? AppColors.raised : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? AppColors.hairlineStrong : AppColors.hairline,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isExpense ? Icons.south_west_rounded : Icons.north_east_rounded,
              size: 16,
              color: selected ? AppColors.text : AppColors.muted,
            ),
            const SizedBox(width: 6),
            Text(
              isExpense ? 'Expense' : 'Income',
              style: AppType.navLabel.copyWith(
                fontSize: 12,
                color: selected ? AppColors.text : AppColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IconTile extends StatelessWidget {
  const _IconTile({
    super.key,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: selected ? AppColors.raised : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? AppColors.hairlineStrong : AppColors.hairline,
          ),
        ),
        child: Icon(
          icon,
          size: 18,
          color: selected ? AppColors.accent : AppColors.muted,
        ),
      ),
    );
  }
}
