import 'package:flutter/material.dart';
import '../colors.dart';
import '../db/db_helpers.dart';
import '../models/transaction.dart';
import '../models/account.dart';
import '../models/category.dart';
import '../widgets/widgets.dart';
import '../widgets/add_transaction_sheet.dart';
import '../widgets/transaction_widgets.dart';
import '../widgets/bottom_sheet.dart';
import '../widgets/settings_widgets.dart';
import 'dart:async';
import '../utils/utils.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  List<AppTransaction> _transactions = [];
  List<Account> _accounts = [];
  List<Category> _categories = [];
  bool _loading = true;
  String _searchQuery = '';
  DateTime _selectedDate =
      DateTime(DateTime.now().year, DateTime.now().month, 1);

  @override
  void initState() {
    super.initState();
    _refresh();
    DBHelpers.refreshNotifier.addListener(_refresh);
  }

  @override
  void dispose() {
    DBHelpers.refreshNotifier.removeListener(_refresh);
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    _accounts = await DBHelpers.fetchAccounts();
    _categories = await DBHelpers.fetchCategories();
    _transactions = await DBHelpers.fetchTransactions();
    setState(() => _loading = false);
  }

  List<AppTransaction> get _filteredTransactions {
    // Filter by month first
    final firstOfMonth = _selectedDate;
    final lastOfMonth =
        DateTime(_selectedDate.year, _selectedDate.month + 1, 0, 23, 59, 59);

    var filtered = _transactions.where((t) {
      final date = DateTime.tryParse(t.date);
      if (date == null) return false;
      return date.isAfter(firstOfMonth.subtract(const Duration(seconds: 1))) &&
          date.isBefore(lastOfMonth.add(const Duration(seconds: 1)));
    }).toList();

    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((t) {
        final cat = _categories.firstWhere(
          (c) => c.id == t.categoryId,
          orElse: () => Category(name: '', color: '0xFF000000', icon: ''),
        );
        final note = t.note ?? '';
        final name = t.name ?? '';
        return cat.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            note.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            name.toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList();
    }

    return filtered;
  }

  // Group transactions by date
  Map<DateTime, List<AppTransaction>> get _groupedTransactions {
    final filtered = _filteredTransactions
      ..sort((a, b) => b.date.compareTo(a.date));

    final Map<DateTime, List<AppTransaction>> grouped = {};
    for (final tx in filtered) {
      final date = DateTime.tryParse(tx.date);
      if (date != null) {
        final dateOnly = DateTime(date.year, date.month, date.day);
        grouped.putIfAbsent(dateOnly, () => []).add(tx);
      }
    }
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    // If not loading, auto-refresh periodically or based on some trigger if needed,
    // but for now let's just make sure it's fresh when screen is built.
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildMonthSelector(),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _refresh,
                    child: _buildBody(),
                  ),
          ),
        ],
      ),
      floatingActionButton: AppFAB(
        icon: Icons.add_rounded,
        tooltip: 'Add Transaction',
        onTap: () => showAddTransactionSheet(
          context,
          onSaved: _refresh,
        ),
      ),
    );
  }

  Widget _buildMonthSelector() {
    return MonthSelector(
      selectedDate: _selectedDate,
      onMonthSelected: (date) {
        setState(() {
          _selectedDate = date;
        });
      },
    );
  }

  // Removed unused _formatMonth

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const TextFont(
        text: 'Transactions',
        fontSize: 24,
        fontWeight: FontWeight.bold,
      ),
      elevation: 0,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(70),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Container(
            height: 52,
            decoration: BoxDecoration(
              color: Theme.of(context)
                  .colorScheme
                  .surfaceContainer
                  .withOpacity(0.8),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: Theme.of(context).colorScheme.outline.withOpacity(0.08),
                width: 1,
              ),
            ),
            child: TextField(
              onChanged: (q) => setState(() => _searchQuery = q),
              style: const TextStyle(fontSize: 16),
              cursorColor: Theme.of(context).colorScheme.primary,
              decoration: InputDecoration(
                hintText: 'Search transactions...',
                hintStyle: TextStyle(
                  color: AppColors.getTextLight(context).withOpacity(0.5),
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                ),
                prefixIcon: Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Icon(
                    Icons.search_rounded,
                    color:
                        Theme.of(context).colorScheme.primary.withOpacity(0.6),
                    size: 20,
                  ),
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 13),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_transactions.isEmpty) {
      return const NoTransactions();
    }

    final grouped = _groupedTransactions;
    if (grouped.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 64,
              color: AppColors.getTextLight(context),
            ),
            const SizedBox(height: 16),
            TextFont(
              text: 'No matching transactions',
              fontSize: 16,
              textColor: AppColors.getTextLight(context),
            ),
          ],
        ),
      );
    }

    final dates = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    double totalIncome = 0;
    double totalExpense = 0;
    int totalTransactions = _filteredTransactions.length;

    for (var tx in _filteredTransactions) {
      if (tx.amount >= 0) {
        totalIncome += tx.amount;
      } else {
        totalExpense += tx.amount;
      }
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 100),
      itemCount: dates.length + 1 + (totalTransactions > 0 ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == 0) {
          return TransactionsEntriesSpendingSummary(
            show: true,
            income: totalIncome,
            expense: totalExpense,
            netSpending: totalIncome + totalExpense,
          );
        }

        if (index == dates.length + 1) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              children: [
                TextFont(
                  text:
                      'Total cash flow: ${formatAmount(totalIncome + totalExpense)}',
                  fontSize: 13,
                  textColor: AppColors.getTextLight(context),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                TextFont(
                  text:
                      '$totalTransactions transaction${totalTransactions == 1 ? '' : 's'}',
                  fontSize: 13,
                  textColor: AppColors.getTextLight(context),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        final date = dates[index - 1];
        final transactions = grouped[date]!;
        final dayTotal =
            transactions.fold<double>(0, (sum, t) => sum + t.amount);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DateDivider(
              date: date,
              total: dayTotal,
            ),
            ...transactions.map((tx) {
              final account = _accounts.firstWhere(
                (a) => a.id == tx.accountId,
                orElse: () =>
                    Account(id: tx.accountId, name: 'Unknown', balance: 0),
              );
              final category = _categories.firstWhere(
                (c) => c.id == tx.categoryId,
                orElse: () => Category(
                    id: tx.categoryId,
                    name: 'Unknown',
                    color: null,
                    icon: null),
              );
              return Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                child: TransactionEntry(
                  transaction: tx,
                  category: category,
                  account: account,
                  onTap: () => showAddTransactionSheet(
                    context,
                    transaction: tx,
                    onSaved: _refresh,
                  ),
                  onLongPress: () => _showTransactionOptions(tx),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  void _showTransactionOptions(AppTransaction tx) async {
    await openBottomSheet(
      context,
      child: PopupFramework(
        title: 'Transaction Options',
        child: Column(
          children: [
            SettingsContainer(
              title: 'Edit Transaction',
              icon: Icons.edit_rounded,
              onTap: () {
                Navigator.pop(context);
                showAddTransactionSheet(
                  context,
                  transaction: tx,
                  onSaved: _refresh,
                );
              },
            ),
            SettingsContainer(
              title: 'Delete Transaction',
              icon: Icons.delete_rounded,
              iconColor: AppColors.getExpenseColor(context),
              onTap: () async {
                Navigator.pop(context);
                final confirm = await showConfirmationSheet(
                  context,
                  title: 'Delete Transaction?',
                  description: 'This action cannot be undone.',
                  confirmText: 'Delete',
                  confirmColor: AppColors.getExpenseColor(context),
                  icon: Icons.delete_rounded,
                );
                if (confirm && tx.id != null) {
                  await DBHelpers.deleteTransaction(tx.id!);
                  _refresh();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
