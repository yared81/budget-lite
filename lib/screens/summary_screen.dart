import 'package:flutter/material.dart';
import '../colors.dart';
import '../db/db_helpers.dart';
import '../models/transaction.dart';
import '../models/category.dart';
import '../widgets/widgets.dart';

/// Full summary screen accessed from More Actions page
class SummaryScreen extends StatefulWidget {
  const SummaryScreen({super.key});

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  List<CategorySpending> _chartData = [];
  bool _loading = true;
  int _selectedIndex = -1;

  // Date range state
  late DateTime _startDate;
  late DateTime _endDate;

  // Stats
  double _totalIncome = 0;
  double _totalExpense = 0;
  int _transactionCount = 0;

  @override
  void initState() {
    super.initState();
    // Default to current month
    final now = DateTime.now();
    _startDate = DateTime(now.year, now.month, 1);
    _endDate = now;
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);

    final transactions = await DBHelpers.fetchTransactions();
    final categories = await DBHelpers.fetchCategories();

    // Filter by date range
    final filtered = transactions.where((t) {
      final date = DateTime.tryParse(t.date);
      if (date == null) return false;
      return date.isAfter(_startDate.subtract(const Duration(days: 1))) &&
          date.isBefore(_endDate.add(const Duration(days: 1)));
    }).toList();

    // Calculate totals
    double income = 0;
    double expense = 0;
    for (final t in filtered) {
      if (t.amount >= 0) {
        income += t.amount;
      } else {
        expense += t.amount.abs();
      }
    }

    // Group by category (expenses only for pie chart)
    final Map<int, double> byCat = {};
    for (final t in filtered.where((t) => t.amount < 0)) {
      byCat[t.categoryId] = (byCat[t.categoryId] ?? 0) + t.amount.abs();
    }

    // Build chart data
    final chartData = <CategorySpending>[];
    final sortedEntries = byCat.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    for (final entry in sortedEntries) {
      final cat = categories.firstWhere(
        (c) => c.id == entry.key,
        orElse: () =>
            Category(id: entry.key, name: 'Unknown', color: null, icon: null),
      );
      chartData.add(CategorySpending(category: cat, amount: entry.value));
    }

    setState(() {
      _chartData = chartData;
      _totalIncome = income;
      _totalExpense = expense;
      _transactionCount = filtered.length;
      _loading = false;
    });
  }

  void _selectDateRange() async {
    final range = await showDateRangePresets(context);
    if (range != null) {
      setState(() {
        _startDate = range.start;
        _endDate = range.end;
      });
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final netBalance = _totalIncome - _totalExpense;

    return Scaffold(
      appBar: AppBar(
        title: const TextFont(
          text: 'Summary',
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Date range selector
                  _buildDateRangeCard(),
                  const SizedBox(height: 20),

                  // Summary stats cards
                  _buildStatsRow(),
                  const SizedBox(height: 24),

                  // Pie chart section
                  _buildPieChartSection(),
                  const SizedBox(height: 24),

                  // Category breakdown
                  _buildCategoryBreakdown(),
                ],
              ),
            ),
    );
  }

  Widget _buildDateRangeCard() {
    return Tappable(
      onTap: _selectDateRange,
      color: Theme.of(context).colorScheme.secondaryContainer.withOpacity(0.5),
      borderRadius: 16,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.date_range_rounded,
                color: Theme.of(context).colorScheme.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFont(
                    text: 'Date Range',
                    fontSize: 13,
                    textColor: AppColors.getTextLight(context),
                  ),
                  const SizedBox(height: 4),
                  TextFont(
                    text: _formatDateRange(),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 18,
              color: Theme.of(context).colorScheme.secondary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(
          flex: 4,
          child: _buildStatCard(
            'Income',
            _totalIncome,
            Icons.arrow_downward_rounded,
            AppColors.getIncomeColor(context),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 4,
          child: _buildStatCard(
            'Expense',
            _totalExpense,
            Icons.arrow_upward_rounded,
            AppColors.getExpenseColor(context),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 3,
          child: _buildStatCard(
            'Net',
            _totalIncome - _totalExpense,
            _totalIncome >= _totalExpense
                ? Icons.trending_up_rounded
                : Icons.trending_down_rounded,
            _totalIncome >= _totalExpense
                ? AppColors.getIncomeColor(context)
                : AppColors.getExpenseColor(context),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
      String label, double amount, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Flexible(
                child: TextFont(
                  text: label,
                  fontSize: 11,
                  textColor: color,
                  fontWeight: FontWeight.w600,
                  maxLines: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: TextFont(
              text: '\$${amount.abs().toStringAsFixed(0)}',
              fontSize: 15,
              fontWeight: FontWeight.bold,
              textColor: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPieChartSection() {
    return Container(
      padding: const EdgeInsets.all(20),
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
      child: Column(
        children: [
          const TextFont(
            text: 'Spending by Category',
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
          const SizedBox(height: 20),
          Center(
            child: SpendingPieChart(
              data: _chartData,
              size: 200,
              onSectionTap: (index) {
                setState(() {
                  _selectedIndex = _selectedIndex == index ? -1 : index;
                });
              },
            ),
          ),
          const SizedBox(height: 16),
          TextFont(
            text: '$_transactionCount transactions',
            fontSize: 13,
            textColor: AppColors.getTextLight(context),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryBreakdown() {
    if (_chartData.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.pie_chart_outline_rounded,
                size: 48,
                color: AppColors.getTextLight(context),
              ),
              const SizedBox(height: 12),
              TextFont(
                text: 'No expenses in this period',
                fontSize: 15,
                textColor: AppColors.getTextLight(context),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TextFont(
            text: 'Category Breakdown',
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
          const SizedBox(height: 12),
          PieChartLegend(
            data: _chartData,
            selectedIndex: _selectedIndex,
            onItemTap: (index) {
              setState(() {
                _selectedIndex = _selectedIndex == index ? -1 : index;
              });
            },
          ),
        ],
      ),
    );
  }

  String _formatDateRange() {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];

    if (_startDate.month == _endDate.month &&
        _startDate.year == _endDate.year) {
      return '${months[_startDate.month - 1]} ${_startDate.day} - ${_endDate.day}, ${_endDate.year}';
    }

    return '${months[_startDate.month - 1]} ${_startDate.day} - ${months[_endDate.month - 1]} ${_endDate.day}';
  }
}
