import 'package:flutter/material.dart';
import '../colors.dart';
import '../models/transaction.dart';
import '../models/category.dart';
import '../models/account.dart';
import 'core_widgets.dart';
import 'category_widgets.dart';
import '../utils/utils.dart';

/// Transaction list tile styled like budget app
class TransactionEntry extends StatelessWidget {
  const TransactionEntry({
    super.key,
    required this.transaction,
    required this.category,
    required this.account,
    this.onTap,
    this.onLongPress,
  });

  final AppTransaction transaction;
  final Category category;
  final Account account;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.amount >= 0;
    final amountColor = isIncome
        ? AppColors.getIncomeColor(context)
        : AppColors.getExpenseColor(context);

    return Tappable(
      onTap: onTap,
      onLongPress: onLongPress,
      color: Colors.transparent, // Make it transparent
      borderRadius: 15,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            CategoryIcon(category: category, size: 32, padding: 14),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFont(
                    text: transaction.name ??
                        (transaction.note?.isNotEmpty == true
                            ? transaction.note!
                            : category.name),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  // Removed account info row
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isIncome
                          ? Icons.arrow_drop_up_rounded
                          : Icons.arrow_drop_down_rounded,
                      size: 24,
                      color: amountColor,
                    ),
                    TextFont(
                      text: formatAmount(
                        transaction.amount.abs(),
                        showSymbol: true,
                      ),
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      textColor: amountColor,
                    ),
                  ],
                ),
                // TextFont(
                //   text: category.name,
                //   fontSize: 12,
                //   textColor: AppColors.getTextLight(context),
                // ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Date divider for transaction lists
class DateDivider extends StatelessWidget {
  const DateDivider({super.key, required this.date, this.total});

  final DateTime date;
  final double? total;

  @override
  Widget build(BuildContext context) {
    final isToday = _isToday(date);
    final isYesterday = _isYesterday(date);

    String label;
    if (isToday) {
      label = 'Today, ${_monthName(date.month)} ${date.day}';
    } else if (isYesterday) {
      label = 'Yesterday, ${_monthName(date.month)} ${date.day}';
    } else {
      label =
          '${_weekdayFullName(date.weekday)}, ${_monthName(date.month)} ${date.day}${date.year != DateTime.now().year ? ', ${date.year}' : ''}';
    }

    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 20, bottom: 8),
      child: Row(
        children: [
          TextFont(
            text: label,
            fontSize: 13,
            textColor: AppColors.getTextLight(context),
          ),
          const Spacer(),
          if (total != null)
            TextFont(
              text: (total! >= 0 ? '' : '-') + formatAmount(total!.abs()),
              fontSize: 13,
              textColor: AppColors.getTextLight(context),
            ),
        ],
      ),
    );
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  bool _isYesterday(DateTime date) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return date.year == yesterday.year &&
        date.month == yesterday.month &&
        date.day == yesterday.day;
  }

  String _weekdayFullName(int weekday) {
    const names = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return names[weekday - 1];
  }

  String _monthName(int month) {
    const names = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return names[month - 1];
  }
}

class TransactionsEntriesSpendingSummary extends StatelessWidget {
  const TransactionsEntriesSpendingSummary({
    required this.show,
    required this.netSpending,
    required this.income,
    required this.expense,
    super.key,
  });

  final bool show;
  final double netSpending;
  final double income;
  final double expense;

  @override
  Widget build(BuildContext context) {
    if (!show) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Tappable(
        onTap: () {},
        color: Theme.of(
          context,
        ).colorScheme.secondaryContainer.withOpacity(0.4),
        borderRadius: 12,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          child: Row(
            children: [
              Expanded(
                child: _buildItem(
                  context,
                  expense.abs(),
                  AppColors.getExpenseColor(context),
                  Icons.arrow_drop_down_rounded,
                ),
              ),
              Expanded(
                child: _buildItem(
                  context,
                  income.abs(),
                  AppColors.getIncomeColor(context),
                  Icons.arrow_drop_up_rounded,
                ),
              ),
              Expanded(
                child: Center(
                  child: TextFont(
                    text: '= ${formatAmount(netSpending.abs())}',
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItem(
    BuildContext context,
    double amount,
    Color color,
    IconData icon,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: color, size: 24),
        Flexible(
          child: TextFont(
            text: formatAmount(amount),
            fontSize: 15,
            textColor: color,
            fontWeight: FontWeight.w600,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

/// Empty state for no transactions
class NoTransactions extends StatelessWidget {
  const NoTransactions({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.receipt_long_rounded,
              size: 64,
              color: AppColors.getTextLight(context),
            ),
            const SizedBox(height: 16),
            TextFont(
              text: 'No transactions yet',
              fontSize: 18,
              fontWeight: FontWeight.w600,
              textColor: AppColors.getTextLight(context),
            ),
            const SizedBox(height: 8),
            TextFont(
              text: 'Tap the + button to add your first transaction',
              fontSize: 14,
              textColor: AppColors.getTextLight(context),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Transaction amount display with animation
class AmountDisplay extends StatelessWidget {
  const AmountDisplay({
    super.key,
    required this.amount,
    this.prefix = '',
    this.fontSize = 32,
    this.showSign = true,
    this.currencySymbol = '\$',
  });

  final double amount;
  final String prefix;
  final double fontSize;
  final bool showSign;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    final isPositive = amount >= 0;
    final color = showSign
        ? (isPositive
            ? AppColors.getIncomeColor(context)
            : AppColors.getExpenseColor(context))
        : null;

    String sign = '';
    if (showSign && amount > 0) sign = '+';

    return TextFont(
      text: '$prefix$sign${formatAmount(amount.abs(), showSymbol: true)}',
      fontSize: fontSize,
      fontWeight: FontWeight.bold,
      textColor: color,
    );
  }
}
