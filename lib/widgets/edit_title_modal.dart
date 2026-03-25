import 'package:flutter/material.dart';
import '../models/title_model.dart';
import '../models/category.dart';

class EditTitleModal extends StatefulWidget {
  final TitleModel? titleModel;
  final List<Category> categories;
  final void Function(TitleModel) onSave;

  const EditTitleModal({super.key, this.titleModel, required this.categories, required this.onSave});

  @override
  State<EditTitleModal> createState() => _EditTitleModalState();
}

class _EditTitleModalState extends State<EditTitleModal> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  int? _defaultCategoryId;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.titleModel?.name ?? '');
    _defaultCategoryId = widget.titleModel?.defaultCategoryId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.titleModel == null ? 'Add Title' : 'Edit Title'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Payee/Merchant Name'),
              validator: (v) => v == null || v.trim().isEmpty ? 'Name required' : null,
            ),
            DropdownButtonFormField<int?>(
              hint: const Text('No Autolink'),
              value: _defaultCategoryId,
              items: [
                const DropdownMenuItem(value: null, child: Text('No Autolink')),
                ...widget.categories.map((c) => DropdownMenuItem(
                      value: c.id, child: Text(c.name))),
              ],
              onChanged: (v) => setState(() => _defaultCategoryId = v),
              decoration: const InputDecoration(labelText: 'Default Category'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final title = TitleModel(
                id: widget.titleModel?.id,
                name: _nameController.text.trim(),
                defaultCategoryId: _defaultCategoryId,
              );
              widget.onSave(title);
              Navigator.pop(context);
            }
          },
          child: const Text('Save'),
        )
      ],
    );
  }
}
