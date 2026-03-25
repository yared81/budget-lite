import 'package:flutter/material.dart';
import '../db/db_helpers.dart';
import '../models/title_model.dart';
import '../models/category.dart';
import 'edit_title_modal.dart';

class TitlesCrudTile extends StatefulWidget {
  const TitlesCrudTile({super.key});

  @override
  State<TitlesCrudTile> createState() => _TitlesCrudTileState();
}

class _TitlesCrudTileState extends State<TitlesCrudTile> {
  List<TitleModel> _titles = [];
  List<Category> _categories = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    _titles = await DBHelpers.fetchTitles();
    _categories = await DBHelpers.fetchCategories();
    setState(() => _loading = false);
  }

  void _showEdit([TitleModel? editing]) async {
    await showDialog(
      context: context,
      builder: (_) => EditTitleModal(
        titleModel: editing,
        categories: _categories,
        onSave: (t) async {
          if (editing == null) {
            await DBHelpers.insertTitle(t);
          } else {
            await DBHelpers.updateTitle(t);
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
        title: const Text('Titles (Payees/Merchants)'),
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
              : _titles.isEmpty
                  ? const ListTile(title: Text('No titles'))
                  : Column(
                      children: _titles.map((t) => ListTile(
                        title: Text(t.name),
                        subtitle: t.defaultCategoryId != null
                            ? Text('Auto-link: ${_categories.firstWhere((c) => c.id == t.defaultCategoryId, orElse: () => Category(id: -1, name: 'Unknown', color: null, icon: null)).name}')
                            : const Text('No default category'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () => _showEdit(t),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () async {
                                await DBHelpers.deleteTitle(t.id!);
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
