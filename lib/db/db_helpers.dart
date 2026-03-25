import '../models/account.dart';
import '../models/category.dart';
import '../models/transaction.dart';
import '../models/budget.dart';
import '../models/subscription.dart';
import '../models/title_model.dart';
import 'app_database.dart';
import 'package:flutter/foundation.dart' hide Category;

class DBHelpers {
  static final ValueNotifier<int> refreshNotifier = ValueNotifier(0);

  static void triggerRefresh() {
    refreshNotifier.value++;
  }

  /// TITLES CRUD
  static Future<List<TitleModel>> fetchTitles() async {
    final db = await AppDatabase.instance;
    final maps = await db.query('titles');
    return maps.map((x) => TitleModel.fromMap(x)).toList();
  }

  static Future<int> insertTitle(TitleModel t) async {
    final db = await AppDatabase.instance;
    return db.insert('titles', t.toMap());
  }

  static Future<int> updateTitle(TitleModel t) async {
    final db = await AppDatabase.instance;
    return db.update('titles', t.toMap(), where: 'id=?', whereArgs: [t.id]);
  }

  static Future<int> deleteTitle(int id) async {
    final db = await AppDatabase.instance;
    return db.delete('titles', where: 'id=?', whereArgs: [id]);
  }

  /// ACCOUNTS CRUD
  static Future<List<Account>> fetchAccounts() async {
    final db = await AppDatabase.instance;
    final maps = await db.query('accounts');
    return maps.map((x) => Account.fromMap(x)).toList();
  }

  static Future<int> insertAccount(Account a) async {
    final db = await AppDatabase.instance;
    final res = await db.insert('accounts', a.toMap());
    if (res > 0) triggerRefresh();
    return res;
  }

  static Future<int> updateAccount(Account a) async {
    final db = await AppDatabase.instance;
    final res = await db
        .update('accounts', a.toMap(), where: 'id=?', whereArgs: [a.id]);
    if (res > 0) triggerRefresh();
    return res;
  }

  static Future<int> deleteAccount(int id) async {
    final db = await AppDatabase.instance;
    final res = await db.delete('accounts', where: 'id=?', whereArgs: [id]);
    if (res > 0) triggerRefresh();
    return res;
  }

  /// CATEGORIES CRUD
  static Future<List<Category>> fetchCategories() async {
    final db = await AppDatabase.instance;
    final maps = await db.query('categories');
    return maps.map((x) => Category.fromMap(x)).toList();
  }

  static Future<int> insertCategory(Category c) async {
    final db = await AppDatabase.instance;
    return db.insert('categories', c.toMap());
  }

  static Future<int> updateCategory(Category c) async {
    final db = await AppDatabase.instance;
    return db.update('categories', c.toMap(), where: 'id=?', whereArgs: [c.id]);
  }

  static Future<int> deleteCategory(int id) async {
    final db = await AppDatabase.instance;
    return db.delete('categories', where: 'id=?', whereArgs: [id]);
  }

  /// TRANSACTIONS CRUD
  static Future<List<AppTransaction>> fetchTransactions() async {
    final db = await AppDatabase.instance;
    final maps = await db.query('transactions');
    return maps.map((x) => AppTransaction.fromMap(x)).toList();
  }

  static Future<Map<int, int>> getTransactionCounts() async {
    final db = await AppDatabase.instance;
    final List<Map<String, dynamic>> maps = await db.rawQuery(
        'SELECT account_id, COUNT(*) as count FROM transactions GROUP BY account_id');
    return {
      for (var map in maps) map['account_id'] as int: map['count'] as int
    };
  }

  static Future<int> insertTransaction(AppTransaction t) async {
    final db = await AppDatabase.instance;
    final res = await db.insert('transactions', t.toMap());
    if (res > 0) {
      await _updateAccountBalance(t.accountId, t.amount);
      triggerRefresh();
    }
    return res;
  }

  static Future<int> updateTransaction(AppTransaction t) async {
    final db = await AppDatabase.instance;
    // Get old transaction to adjust balance
    final oldMaps =
        await db.query('transactions', where: 'id=?', whereArgs: [t.id]);
    if (oldMaps.isNotEmpty) {
      final oldTx = AppTransaction.fromMap(oldMaps.first);
      // Remove old amount, add new amount
      await _updateAccountBalance(oldTx.accountId, -oldTx.amount);
      await _updateAccountBalance(t.accountId, t.amount);
    }
    final res = await db
        .update('transactions', t.toMap(), where: 'id=?', whereArgs: [t.id]);
    if (res > 0) triggerRefresh();
    return res;
  }

  static Future<int> deleteTransaction(int id) async {
    final db = await AppDatabase.instance;
    final maps = await db.query('transactions', where: 'id=?', whereArgs: [id]);
    if (maps.isNotEmpty) {
      final tx = AppTransaction.fromMap(maps.first);
      await _updateAccountBalance(tx.accountId, -tx.amount);
    }
    final res = await db.delete('transactions', where: 'id=?', whereArgs: [id]);
    if (res > 0) triggerRefresh();
    return res;
  }

  static Future<void> _updateAccountBalance(
      int accountId, double change) async {
    final db = await AppDatabase.instance;
    await db.rawUpdate('UPDATE accounts SET balance = balance + ? WHERE id = ?',
        [change, accountId]);
  }

  /// BUDGETS CRUD
  static Future<List<Budget>> fetchBudgets() async {
    final db = await AppDatabase.instance;
    final maps = await db.query('budgets');
    return maps.map((x) => Budget.fromMap(x)).toList();
  }

  static Future<int> insertBudget(Budget b) async {
    final db = await AppDatabase.instance;
    return db.insert('budgets', b.toMap());
  }

  static Future<int> updateBudget(Budget b) async {
    final db = await AppDatabase.instance;
    return db.update('budgets', b.toMap(), where: 'id=?', whereArgs: [b.id]);
  }

  static Future<int> deleteBudget(int id) async {
    final db = await AppDatabase.instance;
    return db.delete('budgets', where: 'id=?', whereArgs: [id]);
  }

  /// SUBSCRIPTIONS CRUD
  static Future<List<Subscription>> fetchSubscriptions() async {
    final db = await AppDatabase.instance;
    final maps = await db.query('subscriptions');
    return maps.map((x) => Subscription.fromMap(x)).toList();
  }

  static Future<int> insertSubscription(Subscription s) async {
    final db = await AppDatabase.instance;
    return db.insert('subscriptions', s.toMap());
  }

  static Future<int> updateSubscription(Subscription s) async {
    final db = await AppDatabase.instance;
    return db
        .update('subscriptions', s.toMap(), where: 'id=?', whereArgs: [s.id]);
  }

  static Future<int> deleteSubscription(int id) async {
    final db = await AppDatabase.instance;
    return db.delete('subscriptions', where: 'id=?', whereArgs: [id]);
  }
}
