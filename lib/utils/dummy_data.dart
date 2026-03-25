import '../db/db_helpers.dart';
import '../models/account.dart';
import '../models/transaction.dart';

class DummyData {
  static Future<void> insertDummyData() async {
    // 1. Fetch existing data
    final accounts = await DBHelpers.fetchAccounts();
    final categories = await DBHelpers.fetchCategories();

    if (categories.isEmpty) return;

    // 2. Add an extra account if we don't have enough
    int mainAccountId = accounts.isNotEmpty ? accounts.first.id! : 1;
    if (accounts.length < 2) {
      await DBHelpers.insertAccount(Account(
        name: 'Savings Account',
        balance: 5000.0,
        color: '0xFF4CAF50',
      ));
    }

    final List<Map<String, dynamic>> dummyTx = [
      {
        'name': 'Starbucks Coffee',
        'amount': -6.50,
        'category': 'Dining',
        'date': DateTime.now().subtract(const Duration(hours: 2)),
      },
      {
        'name': 'Monthly Salary',
        'amount': 3500.00,
        'category': 'Income',
        'date': DateTime.now().subtract(const Duration(days: 1, hours: 5)),
      },
      {
        'name': 'Whole Foods Market',
        'amount': -84.20,
        'category': 'Groceries',
        'date': DateTime.now().subtract(const Duration(days: 2)),
      },
      {
        'name': 'Netflix Subscription',
        'amount': -15.99,
        'category': 'Others',
        'date': DateTime.now().subtract(const Duration(days: 3)),
      },
      {
        'name': 'Gas Station',
        'amount': -45.00,
        'category': 'Transit',
        'date': DateTime.now().subtract(const Duration(days: 4)),
      },
      {
        'name': 'Uber Ride',
        'amount': -12.50,
        'category': 'Transit',
        'date': DateTime.now().subtract(const Duration(days: 5)),
      },
      {
        'name': 'Dinner at Italian Place',
        'amount': -42.00,
        'category': 'Dining',
        'date': DateTime.now().subtract(const Duration(days: 6)),
      },
      {
        'name': 'Apple Store - iPhone Case',
        'amount': -49.00,
        'category': 'Shopping',
        'date': DateTime.now().subtract(const Duration(days: 10)),
      },
      {
        'name': 'Gym Membership',
        'amount': -50.00,
        'category': 'Others',
        'date': DateTime.now().subtract(const Duration(days: 15)),
      },
      {
        'name': 'Freelance Project Pay',
        'amount': 1200.00,
        'category': 'Income',
        'date': DateTime.now().subtract(const Duration(days: 20)),
      },
    ];

    for (var txData in dummyTx) {
      final category = categories.firstWhere(
        (c) => c.name == txData['category'],
        orElse: () => categories.first,
      );

      await DBHelpers.insertTransaction(AppTransaction(
        name: txData['name'],
        amount: txData['amount'],
        date: (txData['date'] as DateTime).toIso8601String(),
        accountId: mainAccountId,
        categoryId: category.id!,
        note: 'Imported dummy data',
      ));
    }
  }
}
