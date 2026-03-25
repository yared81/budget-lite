import 'package:flutter/material.dart';
import '../db/db_helpers.dart';
import '../models/budget.dart';
import '../models/category.dart';
import 'edit_budget_modal.dart';

class BudgetsCrudTile extends StatefulWidget {
  const BudgetsCrudTile({super.key});

  @override
  State<BudgetsCrudTile> createState() => _BudgetsCrudTileState();
}

class _BudgetsCrudTileState extends State<BudgetsCrudTile> {
  List<Budget> _budgets = [];
  List<Category> _categories = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    _budgets = await DBHelpers.fetchBudgets();
    _categories = await DBHelpers.fetchCategories();
    setState(() => _loading = false);
  }

  void _showEdit([Budget? editing]) async {
    await showDialog(
      context: context,
      builder: (_) => EditBudgetModal(
        budget: editing,
        categories: _categories,
        onSave: (b) async {
          if (editing == null) {
            await DBHelpers.insertBudget(b);
          } else {
            await DBHelpers.updateBudget(b);
          }
          _refresh();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ExpansionTile(
        title: const Text('Budgets'),
        trailing: IconButton(
          icon: const Icon(Icons.add),
          onPressed: () => _showEdit(),
        ),
        children: [
          _loading
              ? const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                )
              : _budgets.isEmpty
                  ? const ListTile(title: Text('No budgets'))
                  : Column(
                      children: _budgets
                          .map((b) => ListTile(
                                title: Text(_categories
                                    .firstWhere(
                                      (c) => c.id == b.categoryId,
                                      orElse: () => Category(
                                          id: b.categoryId,
                                          name: 'Unknown',
                                          color: null,
                                          icon: null),
                                    )
                                    .name),
                                subtitle: Text(
                                    'Limit: ${b.amount.toStringAsFixed(2)}'),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit),
                                      onPressed: () => _showEdit(b),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete),
                                      onPressed: () async {
                                        await DBHelpers.deleteBudget(b.id!);
                                        _refresh();
                                      },
                                    ),
                                  ],
                                ),
                              ))
                          .toList(),
                    ),
        ],
      ),
    );
  }
}
