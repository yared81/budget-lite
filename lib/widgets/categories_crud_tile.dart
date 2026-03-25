import 'package:flutter/material.dart';
import '../db/db_helpers.dart';
import '../models/category.dart';
import 'edit_category_modal.dart';

class CategoriesCrudTile extends StatefulWidget {
  const CategoriesCrudTile({super.key});

  @override
  State<CategoriesCrudTile> createState() => _CategoriesCrudTileState();
}

class _CategoriesCrudTileState extends State<CategoriesCrudTile> {
  List<Category> _categories = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    _categories = await DBHelpers.fetchCategories();
    setState(() => _loading = false);
  }

  void _showEdit([Category? editing]) async {
    await showDialog(
      context: context,
      builder: (_) => EditCategoryModal(
        category: editing,
        onSave: (cat) async {
          if (editing == null) {
            await DBHelpers.insertCategory(cat);
          } else {
            await DBHelpers.updateCategory(cat);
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
        title: const Text('Categories'),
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
              : _categories.isEmpty
                  ? const ListTile(title: Text('No categories'))
                  : Column(
                      children: _categories.map((c) => ListTile(
                        leading: c.icon != null && c.icon!.isNotEmpty ? Text(c.icon!, style: const TextStyle(fontSize: 20)) : null,
                        title: Text(c.name),
                        subtitle: c.color != null ? Text('Color: ${c.color}') : null,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () => _showEdit(c),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () async {
                                await DBHelpers.deleteCategory(c.id!);
                                _refresh();
                              },
                            ),
                          ],
                        ),
                      )).toList(),
                    ),
        ],
      ),
    );
  }
}
