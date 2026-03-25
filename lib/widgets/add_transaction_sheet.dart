import 'package:flutter/material.dart';
import '../colors.dart';
import '../db/db_helpers.dart';
import '../models/transaction.dart';
import '../models/category.dart';
import '../models/account.dart';
import '../widgets/widgets.dart';

/// Add/Edit transaction bottom sheet
class AddTransactionSheet extends StatefulWidget {
  const AddTransactionSheet({
    super.key,
    this.transaction,
    this.accounts = const [],
    this.categories = const [],
    this.onSaved,
    this.initialIsExpense,
  });

  final AppTransaction? transaction;
  final List<Account> accounts;
  final List<Category> categories;
  final VoidCallback? onSaved;
  final bool? initialIsExpense;

  @override
  State<AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<AddTransactionSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _amountController;
  late TextEditingController _nameController;
  late TextEditingController _noteController;

  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  int? _selectedAccountId;
  int? _selectedCategoryId;
  bool _isExpense = true;

  @override
  void initState() {
    super.initState();

    if (widget.transaction != null) {
      final tx = widget.transaction!;
      _amountController =
          TextEditingController(text: tx.amount.abs().toStringAsFixed(2));
      _nameController = TextEditingController(text: tx.name ?? '');
      _noteController = TextEditingController(text: tx.note ?? '');
      _selectedAccountId = tx.accountId;
      _selectedCategoryId = tx.categoryId;
      _isExpense = tx.amount < 0;

      final date = DateTime.tryParse(tx.date) ?? DateTime.now();
      _selectedDate = date;
      _selectedTime = TimeOfDay.fromDateTime(date);
    } else {
      _amountController = TextEditingController();
      _nameController = TextEditingController();
      _noteController = TextEditingController();
      _selectedDate = DateTime.now();
      _selectedTime = TimeOfDay.now();
      _selectedAccountId =
          widget.accounts.isNotEmpty ? widget.accounts.first.id : null;
      _selectedCategoryId =
          widget.categories.isNotEmpty ? widget.categories.first.id : null;
      _isExpense = widget.initialIsExpense ?? true;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _nameController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.transaction != null;

    return PopupFramework(
      title: isEditing ? 'Edit Transaction' : 'Add Transaction',
      icon: isEditing ? Icons.edit_rounded : Icons.add_circle_rounded,
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Income/Expense toggle
              _buildTypeToggle(),
              const SizedBox(height: 20),

              // Name/Payee input
              AppTextInput(
                controller: _nameController,
                label: 'Title',
                hint: 'e.g. Starbucks',
                icon: Icons.title_rounded,
                validator: (v) =>
                    v == null || v.isEmpty ? 'Title Required' : null,
              ),
              const SizedBox(height: 16),

              // Amount input
              AmountInput(
                controller: _amountController,
                isExpense: _isExpense,
              ),
              const SizedBox(height: 24),

              // Category selector
              _buildCategorySelector(),
              const SizedBox(height: 16),

              // Account selector
              _buildAccountSelector(),
              const SizedBox(height: 16),

              // Date and time row
              Row(
                children: [
                  Expanded(
                    child: SelectDateTile(
                      selectedDate: _selectedDate,
                      onDateSelected: (date) =>
                          setState(() => _selectedDate = date),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SelectTimeTile(
                      selectedTime: _selectedTime,
                      onTimeSelected: (time) =>
                          setState(() => _selectedTime = time),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Note input
              AppTextInput(
                controller: _noteController,
                label: 'Note (optional)',
                hint: 'Add a note...',
                icon: Icons.notes_rounded,
                maxLines: 2,
              ),
              const SizedBox(height: 24),

              // Save button
              AppButton(
                label: isEditing ? 'Save Changes' : 'Add Transaction',
                icon: isEditing ? Icons.check_rounded : Icons.add_rounded,
                onTap: _saveTransaction,
              ),

              // Delete button for editing
              if (isEditing) ...[
                const SizedBox(height: 12),
                AppButton(
                  label: 'Delete Transaction',
                  icon: Icons.delete_rounded,
                  color: AppColors.getExpenseColor(context).withOpacity(0.15),
                  textColor: AppColors.getExpenseColor(context),
                  onTap: _deleteTransaction,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeToggle() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context)
            .colorScheme
            .surfaceContainerHighest
            .withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Expanded(
            child: _buildToggleButton(
              label: 'Expense',
              icon: Icons.arrow_upward_rounded,
              isSelected: _isExpense,
              color: AppColors.getExpenseColor(context),
              onTap: () => setState(() => _isExpense = true),
            ),
          ),
          Expanded(
            child: _buildToggleButton(
              label: 'Income',
              icon: Icons.arrow_downward_rounded,
              isSelected: !_isExpense,
              color: AppColors.getIncomeColor(context),
              onTap: () => setState(() => _isExpense = false),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleButton({
    required String label,
    required IconData icon,
    required bool isSelected,
    required Color color,
    required VoidCallback onTap,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      child: Material(
        color: isSelected ? color : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: isSelected ? Colors.white : color,
                ),
                const SizedBox(width: 8),
                TextFont(
                  text: label,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  textColor: isSelected ? Colors.white : color,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategorySelector() {
    final category = widget.categories.firstWhere(
      (c) => c.id == _selectedCategoryId,
      orElse: () =>
          Category(id: null, name: 'Select Category', color: null, icon: null),
    );

    return Tappable(
      onTap: () async {
        final selected = await openCategorySelect(
          context,
          categories: widget.categories,
          selectedId: _selectedCategoryId,
        );
        if (selected != null) {
          setState(() => _selectedCategoryId = selected.id);
        }
      },
      color: Theme.of(context).colorScheme.secondaryContainer.withOpacity(0.5),
      borderRadius: 12,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            if (category.id != null)
              CategoryIcon(
                category: category,
                size: 32,
                padding: 12,
                borderRadius: 100,
              )
            else
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.category_rounded,
                  color: Theme.of(context).colorScheme.outline,
                ),
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFont(
                    text: 'Category',
                    fontSize: 12,
                    textColor: AppColors.getTextLight(context),
                  ),
                  const SizedBox(height: 2),
                  TextFont(
                    text: category.name,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_drop_down_rounded,
              size: 28,
              color: Theme.of(context).colorScheme.secondary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountSelector() {
    final account = widget.accounts.firstWhere(
      (a) => a.id == _selectedAccountId,
      orElse: () => Account(id: null, name: 'Select Account', balance: 0),
    );

    Color? accColor;
    if (account.color != null) {
      try {
        accColor = Color(int.parse(account.color!.replaceFirst('0x', '0xFF')));
      } catch (e) {}
    }

    final primaryColor = Theme.of(context).colorScheme.primary;
    final effectiveColor = accColor ?? primaryColor;

    return Tappable(
      onTap: () => _showAccountPicker(),
      color: Theme.of(context).colorScheme.secondaryContainer.withOpacity(0.5),
      borderRadius: 12,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: effectiveColor.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.account_balance_wallet_rounded,
                color: effectiveColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFont(
                    text: 'Account',
                    fontSize: 12,
                    textColor: AppColors.getTextLight(context),
                  ),
                  const SizedBox(height: 2),
                  TextFont(
                    text: account.name,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_drop_down_rounded,
              size: 28,
              color: Theme.of(context).colorScheme.secondary,
            ),
          ],
        ),
      ),
    );
  }

  void _showAccountPicker() async {
    await openBottomSheet(
      context,
      child: PopupFramework(
        title: 'Select Account',
        child: Column(
          children: widget.accounts.map((acc) {
            final isSelected = acc.id == _selectedAccountId;
            Color? accColor;
            if (acc.color != null) {
              try {
                accColor =
                    Color(int.parse(acc.color!.replaceFirst('0x', '0xFF')));
              } catch (e) {}
            }
            return OutlinedButtonStacked(
              text: acc.name,
              icon: Icons.account_balance_wallet_rounded,
              isSelected: isSelected,
              activeColor: accColor,
              onTap: () {
                setState(() => _selectedAccountId = acc.id);
                Navigator.pop(context);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _saveTransaction() async {
    if (!_formKey.currentState!.validate()) return;

    final amountText = _amountController.text.trim();
    if (amountText.isEmpty || double.tryParse(amountText) == null) {
      _showSnackBar('Please enter a valid amount');
      return;
    }

    if (_selectedAccountId == null) {
      _showSnackBar('Please select an account');
      return;
    }

    if (_selectedCategoryId == null) {
      _showSnackBar('Please select a category');
      return;
    }

    double amount = double.parse(amountText);
    if (_isExpense)
      amount = -amount.abs();
    else
      amount = amount.abs();

    final dateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final tx = AppTransaction(
      id: widget.transaction?.id,
      name: _nameController.text.trim().isEmpty
          ? null
          : _nameController.text.trim(),
      amount: amount,
      date: dateTime.toIso8601String(),
      accountId: _selectedAccountId!,
      categoryId: _selectedCategoryId!,
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
    );

    if (widget.transaction == null) {
      await DBHelpers.insertTransaction(tx);
    } else {
      await DBHelpers.updateTransaction(tx);
    }

    widget.onSaved?.call();
    if (mounted) Navigator.pop(context);
  }

  void _deleteTransaction() async {
    final confirm = await showConfirmationSheet(
      context,
      title: 'Delete Transaction?',
      description: 'This action cannot be undone.',
      confirmText: 'Delete',
      confirmColor: AppColors.getExpenseColor(context),
      icon: Icons.delete_rounded,
    );

    if (confirm && widget.transaction?.id != null) {
      await DBHelpers.deleteTransaction(widget.transaction!.id!);
      widget.onSaved?.call();
      if (mounted) Navigator.pop(context);
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

/// Show add transaction bottom sheet
Future<void> showAddTransactionSheet(
  BuildContext context, {
  AppTransaction? transaction,
  VoidCallback? onSaved,
  bool? isExpense,
}) async {
  final accounts = await DBHelpers.fetchAccounts();
  final categories = await DBHelpers.fetchCategories();

  if (!context.mounted) return;

  await openBottomSheet(
    context,
    child: AddTransactionSheet(
      transaction: transaction,
      accounts: accounts,
      categories: categories,
      onSaved: onSaved,
      initialIsExpense: isExpense,
    ),
  );
}
