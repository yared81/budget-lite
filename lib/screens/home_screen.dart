import 'package:flutter/material.dart';
import '../colors.dart';
import '../db/db_helpers.dart';
import '../models/account.dart';
import '../models/transaction.dart';
import '../models/category.dart';
import '../widgets/widgets.dart';
import '../widgets/add_transaction_sheet.dart';
import '../widgets/home_page_wallet_switcher.dart';
import '../utils/utils.dart';
import '../main.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double _netBalance = 1000.0;
  double _monthlyIncome = 0.0;
  double _monthlyExpense = 0.0;
  List<Account> _accounts = [];
  List<Category> _categories = [];
  Map<int, int> _accountTransactionCounts = {};
  bool _loading = true;

  int? _selectedAccountId;
  String _transactionType = 'All'; // All, Expense, Income
  List<AppTransaction> _allTransactions = [];

  late PageController _pageController;
  final int _initialPage = 0; // Assuming an initial page for the PageController

  @override
  void initState() {
    super.initState();
    _pageController =
        PageController(initialPage: _initialPage, viewportFraction: 0.33);
    _refresh();
    DBHelpers.refreshNotifier.addListener(_refresh);
  }

  @override
  void dispose() {
    _pageController.dispose();
    DBHelpers.refreshNotifier.removeListener(_refresh);
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);

    _accounts = await DBHelpers.fetchAccounts();
    _categories = await DBHelpers.fetchCategories();
    _allTransactions = await DBHelpers.fetchTransactions();
    _accountTransactionCounts = await DBHelpers.getTransactionCounts();

    _calculateStats();

    setState(() => _loading = false);
  }

  void _calculateStats() {
    _netBalance = _accounts.fold(0.0, (s, a) => s + a.balance);

    // Filter by current month for income/expense stats
    final now = DateTime.now();
    final firstOfMonth = DateTime(now.year, now.month, 1);
    final lastOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);

    double income = 0;
    double expense = 0;

    for (final tx in _allTransactions) {
      final date = DateTime.tryParse(tx.date);
      if (date != null &&
          date.isAfter(firstOfMonth.subtract(const Duration(seconds: 1))) &&
          date.isBefore(lastOfMonth.add(const Duration(seconds: 1)))) {
        if (_selectedAccountId == null || tx.accountId == _selectedAccountId) {
          if (tx.amount >= 0) {
            income += tx.amount;
          } else {
            expense += tx.amount.abs();
          }
        }
      }
    }

    _monthlyIncome = income;
    _monthlyExpense = expense;
  }

  List<AppTransaction> _getFilteredTransactions() {
    List<AppTransaction> filtered = _allTransactions;

    // Filter by account
    if (_selectedAccountId != null) {
      filtered =
          filtered.where((tx) => tx.accountId == _selectedAccountId).toList();
    }

    // Filter by type
    if (_transactionType == 'Expense') {
      filtered = filtered.where((tx) => tx.amount < 0).toList();
    } else if (_transactionType == 'Income') {
      filtered = filtered.where((tx) => tx.amount >= 0).toList();
    }

    // Sort by date descending
    filtered.sort((a, b) => b.date.compareTo(a.date));

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _refresh,
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  _buildAppBar(),
                  SliverPadding(
                    padding: const EdgeInsets.all(16),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        // Net Balance Card
                        _buildBalanceCard(),

                        // Accounts Switcher
                        const SizedBox(height: 20),
                        HomePageWalletSwitcher(
                          accounts: _accounts,
                          transactionCounts: _accountTransactionCounts,
                          selectedAccountId: _selectedAccountId,
                          onAccountSelected: (id) {
                            setState(() {
                              _selectedAccountId = id;
                              _calculateStats();
                            });
                          },
                        ),
                        const SizedBox(height: 10),

                        // Monthly Stats
                        _buildMonthlyStats(),
                        const SizedBox(height: 24),
                        _buildQuickActions(),
                        const SizedBox(height: 24),
                        _buildRecentTransactionsHeader(),
                        const SizedBox(height: 80),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
      floatingActionButton: AppFAB(
        icon: Icons.add_rounded,
        tooltip: 'Add Transaction',
        onTap: () => _showAddTransaction(false),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 80,
      floating: true,
      pinned: false,
      elevation: 0,
      backgroundColor: Theme.of(context).colorScheme.surface,
      flexibleSpace: FlexibleSpaceBar(
        title: const TextFont(
          text: 'Budget Lite',
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
        titlePadding: const EdgeInsets.only(left: 16, bottom: 16),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: AppIconButton(
            icon: Icons.more_vert_rounded,
            onTap: () {
              // TODO: More options
            },
            size: 40,
            color: Colors.transparent,
          ),
        ),
      ],
    );
  }

  void _showAddTransaction(bool isExpense) async {
    await showAddTransactionSheet(
      context,
      onSaved: _refresh,
      isExpense: isExpense,
    );
  }

  void _editTransaction(AppTransaction tx) async {
    await showAddTransactionSheet(
      context,
      transaction: tx,
      onSaved: _refresh,
    );
  }

  Widget _buildBalanceCard() {
    final isPositive = _netBalance >= 0;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.primary.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.4),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.account_balance_wallet_rounded,
                color: Colors.white70,
                size: 24,
              ),
              const SizedBox(width: 8),
              const TextFont(
                text: 'Total Balance',
                fontSize: 16,
                textColor: Colors.white70,
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFont(
            text: formatAmount(_netBalance, forceDecimals: true),
            fontSize: 42,
            fontWeight: FontWeight.w900,
            textColor: Colors.white,
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                isPositive
                    ? Icons.trending_up_rounded
                    : Icons.trending_down_rounded,
                color: Colors.white70,
                size: 20,
              ),
              const SizedBox(width: 6),
              TextFont(
                text: isPositive ? 'Looking good!' : 'Deficit',
                fontSize: 14,
                textColor: Colors.white70,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyStats() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            label: 'Income',
            amount: _monthlyIncome,
            icon: Icons.arrow_downward_rounded,
            color: AppColors.getIncomeColor(context),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            label: 'Expense',
            amount: _monthlyExpense,
            icon: Icons.arrow_upward_rounded,
            color: AppColors.getExpenseColor(context),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String label,
    required double amount,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.getShadowColor(context).withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              const SizedBox(width: 10),
              TextFont(
                text: label,
                fontSize: 14,
                textColor: AppColors.getTextLight(context),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFont(
            text: formatAmount(amount),
            fontSize: 22,
            fontWeight: FontWeight.bold,
            textColor: color,
          ),
          const SizedBox(height: 4),
          TextFont(
            text: 'This month',
            fontSize: 12,
            textColor: AppColors.getTextLight(context),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFont(
          text: 'Quick Actions',
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildActionTile(
                label: 'Add Income',
                icon: Icons.add_circle_rounded,
                color: AppColors.getIncomeColor(context),
                onTap: () => _showAddTransaction(false),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionTile(
                label: 'Add Expense',
                icon: Icons.remove_circle_rounded,
                color: AppColors.getExpenseColor(context),
                onTap: () => _showAddTransaction(true),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionTile({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Tappable(
      onTap: onTap,
      color: color.withOpacity(0.1),
      borderRadius: 16,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 6),
            Flexible(
              child: TextFont(
                text: label,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                textColor: color,
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentTransactionsHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const TextFont(
              text: 'Recent Transactions',
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
            TextButton(
              onPressed: () {
                MainNavBar.navIndexNotifier.value = 1;
              },
              child: const TextFont(
                text: 'View All',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                textColor: Colors.blueAccent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildFilterTabs(),
        const SizedBox(height: 16),
        ..._buildRecentTransactionsList(),
      ],
    );
  }

  Widget _buildFilterTabs() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Theme.of(context)
            .colorScheme
            .surfaceContainerHighest
            .withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: ['All', 'Expense', 'Income'].map((type) {
          final isSelected = _transactionType == type;
          return Expanded(
            child: Tappable(
              onTap: () => setState(() => _transactionType = type),
              color: isSelected
                  ? Theme.of(context).colorScheme.primary
                  : Colors.transparent,
              borderRadius: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                alignment: Alignment.center,
                child: TextFont(
                  text: type,
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  textColor: isSelected
                      ? Colors.white
                      : Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.6),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  List<Widget> _buildRecentTransactionsList() {
    final transactions = _getFilteredTransactions();
    if (transactions.isEmpty) {
      return [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: NoTransactions(),
        )
      ];
    }

    return transactions.take(10).map((tx) {
      final category = _categories.firstWhere(
        (c) => c.id == tx.categoryId,
        orElse: () => Category(name: 'Category', color: '0xFF000000', icon: ''),
      );
      final account = _accounts.firstWhere(
        (a) => a.id == tx.accountId,
        orElse: () => Account(id: tx.accountId, name: 'Unknown', balance: 0),
      );

      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: TransactionEntry(
          transaction: tx,
          category: category,
          account: account,
          onTap: () => _editTransaction(tx),
        ),
      );
    }).toList();
  }
}
