import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_scaffold.dart';
import '../../app/formatting.dart';
import '../../app/widgets/divided_list.dart';
import '../../app/widgets/panel_card.dart';
import '../../app/widgets/responsive.dart';
import '../../app/widgets/sync_status_dot.dart';
import '../../data/repositories/expenses_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../domain/expense.dart';

class ExpensesScreen extends ConsumerStatefulWidget {
  const ExpensesScreen({super.key});

  @override
  ConsumerState<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends ConsumerState<ExpensesScreen> {
  @override
  void initState() {
    super.initState();
    _syncOnOpen();
  }

  Future<void> _syncOnOpen() async {
    final repo = ref.read(expensesRepositoryProvider);
    try {
      await repo.syncNow();
      await repo.pullFromServer();
    } catch (e) {
      debugPrint('Expenses sync-on-open failed: $e');
    }
  }

  Future<void> _openForm({Expense? existing}) async {
    final result = await showDialog<_ExpenseFormResult>(
      context: context,
      builder: (_) => _ExpenseFormDialog(existing: existing),
    );
    if (result == null) return;
    final repo = ref.read(expensesRepositoryProvider);
    if (existing == null) {
      await repo.createExpense(
        Expense(
          localId: 0,
          serverId: null,
          databaseName: '',
          version: 1,
          syncStatus: 'pending',
          description: result.description,
          category: result.category,
          amount: result.amount,
          expenseDate: result.expenseDate,
          notes: '',
          deletedAt: '',
          createdAt: DateTime.now().toIso8601String(),
          updatedAt: DateTime.now().toIso8601String(),
        ),
      );
    } else {
      await repo.updateExpense(
        existing.copyWith(
          description: result.description,
          category: result.category,
          amount: result.amount,
          expenseDate: result.expenseDate,
        ),
      );
    }
    await repo.syncNow();
  }

  Future<void> _confirmDelete(Expense expense) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete expense?'),
        content: Text('This permanently deletes "${expense.description}".'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final repo = ref.read(expensesRepositoryProvider);
    await repo.deleteExpense(expense.localId);
    await repo.syncNow();
  }

  @override
  Widget build(BuildContext context) {
    final expensesAsync = ref.watch(expensesListProvider);
    final currencySymbol =
        ref.watch(settingsRepositoryProvider).value?.currencySymbol ?? '£';

    return AppScaffold(
      floatingActionButton: FloatingActionButton(
        key: const Key('expenses-add-button'),
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
      body: expensesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('$error')),
        data: (expenses) {
          if (expenses.isEmpty) {
            return const Center(child: Text('No expenses yet.'));
          }
          final total = expenses.fold<double>(0, (sum, e) => sum + e.amount);
          return BoundedContent(
            width: ContentWidth.narrow,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                PanelCard(
                  title: 'Total: ${formatCurrency(currencySymbol, total)}',
                  flushList: true,
                  child: Column(
                    children: dividedList([
                      for (final expense in expenses)
                        ListTile(
                          key: Key('expenses-item-${expense.localId}'),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                          ),
                          title: Text(expense.description),
                          subtitle: Text(
                            '${expense.category.isNotEmpty ? '${expense.category} · ' : ''}${formatDate(expense.expenseDate)}',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                formatCurrency(currencySymbol, expense.amount),
                              ),
                              const SizedBox(width: 8),
                              SyncStatusDot(
                                key: Key(
                                  'expenses-sync-status-${expense.localId}',
                                ),
                                status: expense.syncStatus,
                              ),
                              IconButton(
                                key: Key('expenses-edit-${expense.localId}'),
                                icon: const Icon(Icons.edit_outlined),
                                onPressed: () =>
                                    _openForm(existing: expense),
                              ),
                              IconButton(
                                key: Key('expenses-delete-${expense.localId}'),
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => _confirmDelete(expense),
                              ),
                            ],
                          ),
                        ),
                    ]),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ExpenseFormResult {
  const _ExpenseFormResult({
    required this.description,
    required this.category,
    required this.amount,
    required this.expenseDate,
  });
  final String description;
  final String category;
  final double amount;
  final String expenseDate;
}

class _ExpenseFormDialog extends StatefulWidget {
  const _ExpenseFormDialog({this.existing});
  final Expense? existing;

  @override
  State<_ExpenseFormDialog> createState() => _ExpenseFormDialogState();
}

class _ExpenseFormDialogState extends State<_ExpenseFormDialog> {
  late final _descriptionController = TextEditingController(
    text: widget.existing?.description ?? '',
  );
  late final _categoryController = TextEditingController(
    text: widget.existing?.category ?? '',
  );
  late final _amountController = TextEditingController(
    text: widget.existing != null ? widget.existing!.amount.toString() : '',
  );
  late DateTime _date = widget.existing?.expenseDate.isNotEmpty == true
      ? DateTime.tryParse(widget.existing!.expenseDate) ?? DateTime.now()
      : DateTime.now();

  @override
  void dispose() {
    _descriptionController.dispose();
    _categoryController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _save() {
    final description = _descriptionController.text.trim();
    final amount = double.tryParse(_amountController.text);
    if (description.isEmpty || amount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Description and a valid amount are required'),
        ),
      );
      return;
    }
    Navigator.of(context).pop(
      _ExpenseFormResult(
        description: description,
        category: _categoryController.text.trim(),
        amount: amount,
        expenseDate:
            '${_date.year.toString().padLeft(4, '0')}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existing == null ? 'Add expense' : 'Edit expense'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('expense-description-field'),
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: 'Description'),
              autofocus: true,
            ),
            TextField(
              key: const Key('expense-category-field'),
              controller: _categoryController,
              decoration: const InputDecoration(
                labelText: 'Category (optional)',
              ),
            ),
            TextField(
              key: const Key('expense-amount-field'),
              controller: _amountController,
              decoration: const InputDecoration(labelText: 'Amount'),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              key: const Key('expense-date-button'),
              onPressed: _pickDate,
              child: Text(
                formatDate(
                  '${_date.year.toString().padLeft(4, '0')}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}',
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          key: const Key('expense-save-button'),
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
