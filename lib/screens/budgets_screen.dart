import 'package:flutter/material.dart';
import '../utils/utils.dart';
import '../colors.dart';
import '../db/db_helpers.dart';
import '../models/budget.dart';
import '../models/category.dart';
import '../models/transaction.dart';
import '../widgets/widgets.dart';
import '../widgets/edit_budget_modal.dart';

class BudgetsScreen extends StatefulWidget {
  const BudgetsScreen({super.key});

  @override
  State<BudgetsScreen> createState() => _BudgetsScreenState();
}

class _BudgetsScreenState extends State<BudgetsScreen> {
  List<Budget> _budgets = [];
  bool _loading = true;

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

  List<AppTransaction> _allTransactions = [];

  Future<void> _refresh() async {
    setState(() => _loading = true);
    _budgets = await DBHelpers.fetchBudgets();
    _allTransactions = await DBHelpers.fetchTransactions();
    setState(() => _loading = false);
  }

  double _getSpentForBudget(Budget budget) {
    if (budget.categoryId == null) return 0;
    double total = 0;
    for (var tx in _allTransactions) {
      if (tx.categoryId == budget.categoryId && tx.amount < 0) {
        total += tx.amount.abs();
      }
    }
    return total;
  }

  Future<Category?> _getCategory(int? id) async {
    if (id == null) return null;
    final cats = await DBHelpers.fetchCategories();
    return cats.firstWhere((c) => c.id == id,
        orElse: () =>
            Category(id: id, name: 'Unknown', color: null, icon: null));
  }

  void _showEditBudgetModal([Budget? budget]) async {
    final categories = await DBHelpers.fetchCategories();
    if (!mounted) return;

    openBottomSheet(
      context,
      child: EditBudgetModal(
        budget: budget,
        categories: categories,
        onSave: (newBudget) async {
          if (newBudget.id == null) {
            await DBHelpers.insertBudget(newBudget);
          } else {
            await DBHelpers.updateBudget(newBudget);
          }
          _refresh();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: const TextFont(
          text: 'Budgets',
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _refresh,
              child: _buildBody(),
            ),
      floatingActionButton: AppFAB(
        icon: Icons.add_rounded,
        tooltip: 'Add Budget',
        onTap: () => _showEditBudgetModal(),
      ),
    );
  }

  Widget _buildBody() {
    if (_budgets.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.savings_rounded,
                size: 64,
                color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 24),
            const TextFont(
              text: 'No Budgets Yet',
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
            const SizedBox(height: 8),
            TextFont(
              text: 'Create a budget to track your spending',
              fontSize: 15,
              textColor: AppColors.getTextLight(context),
            ),
            const SizedBox(height: 24),
            AppButton(
              label: 'Create Budget',
              icon: Icons.add_rounded,
              onTap: _showEditBudgetModal,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _budgets.length,
      itemBuilder: (context, index) {
        final budget = _budgets[index];
        return _buildBudgetCard(budget);
      },
    );
  }

  Widget _buildBudgetCard(Budget budget) {
    // Determine card color
    Color budgetColor;
    if (budget.color != null) {
      try {
        budgetColor =
            Color(int.parse(budget.color!.replaceFirst('0x', '0xFF')));
      } catch (e) {
        budgetColor = Theme.of(context).colorScheme.primary;
      }
    } else {
      budgetColor = Theme.of(context).colorScheme.primary;
    }

    final spent = _getSpentForBudget(budget);
    final remaining = budget.amount - spent;
    final progress =
        budget.amount > 0 ? (spent / budget.amount).clamp(0.0, 1.0) : 0.0;
    final isOverBudget = spent > budget.amount;

    final progressColor = isOverBudget
        ? AppColors.getExpenseColor(context)
        : progress > 0.8
            ? AppColors.warningOrange
            : budgetColor;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.getShadowColor(context).withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Tappable(
        onTap: () => _showBudgetDetails(budget),
        borderRadius: 20,
        color: Theme.of(context).colorScheme.surface,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .primary
                          .withOpacity(0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.donut_small_rounded,
                      color: budgetColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextFont(
                          text: budget.name,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        const SizedBox(height: 4),
                        FutureBuilder<Category?>(
                          future: _getCategory(budget.categoryId),
                          builder: (context, snapshot) {
                            return TextFont(
                              text: snapshot.data?.name ?? 'General',
                              fontSize: 13,
                              textColor: AppColors.getTextLight(context),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      TextFont(
                        text: formatAmount(remaining.abs()),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        textColor: isOverBudget
                            ? AppColors.getExpenseColor(context)
                            : null,
                      ),
                      const SizedBox(height: 4),
                      TextFont(
                        text: isOverBudget ? 'Over budget' : 'Remaining',
                        fontSize: 12,
                        textColor: AppColors.getTextLight(context),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Progress bar
              Stack(
                children: [
                  Container(
                    height: 10,
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .outline
                          .withOpacity(0.15),
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 500),
                    height: 10,
                    width: (MediaQuery.of(context).size.width - 72) * progress,
                    decoration: BoxDecoration(
                      color: progressColor,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextFont(
                    text: '${formatAmount(spent)} spent',
                    fontSize: 13,
                    textColor: AppColors.getTextLight(context),
                  ),
                  TextFont(
                    text: 'of ${formatAmount(budget.amount)}',
                    fontSize: 13,
                    textColor: AppColors.getTextLight(context),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showBudgetDetails(Budget budget) {
    openBottomSheet(
      context,
      child: PopupFramework(
        title: budget.name,
        icon: Icons.savings_rounded,
        child: Column(
          children: [
            SettingsContainer(
              title: 'Budget Amount',
              description: formatAmount(budget.amount),
              icon: Icons.attach_money_rounded,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Edit',
                    icon: Icons.edit_rounded,
                    color: Theme.of(context).colorScheme.secondaryContainer,
                    textColor:
                        Theme.of(context).colorScheme.onSecondaryContainer,
                    onTap: () {
                      Navigator.pop(context);
                      _showEditBudgetModal(budget);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppButton(
                    label: 'Delete',
                    icon: Icons.delete_rounded,
                    color: AppColors.getExpenseColor(context).withOpacity(0.15),
                    textColor: AppColors.getExpenseColor(context),
                    onTap: () async {
                      Navigator.pop(context);
                      final confirm = await showConfirmationSheet(
                        context,
                        title: 'Delete Budget?',
                        description: 'This action cannot be undone.',
                        confirmText: 'Delete',
                        confirmColor: AppColors.getExpenseColor(context),
                      );
                      if (confirm && budget.id != null) {
                        await DBHelpers.deleteBudget(budget.id!);
                        _refresh();
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
