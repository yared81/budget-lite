import 'package:flutter/material.dart';
import '../models/category.dart';

class EditCategoryModal extends StatefulWidget {
  final Category? category;
  final void Function(Category) onSave;

  const EditCategoryModal({super.key, this.category, required this.onSave});

  @override
  State<EditCategoryModal> createState() => _EditCategoryModalState();
}

class _EditCategoryModalState extends State<EditCategoryModal> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _iconController;
  late TextEditingController _colorController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.category?.name ?? '');
    _iconController = TextEditingController(text: widget.category?.icon ?? '');
    _colorController = TextEditingController(text: widget.category?.color ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _iconController.dispose();
    _colorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.category == null ? 'Add Category' : 'Edit Category'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (v) => v == null || v.trim().isEmpty ? 'Name required' : null,
            ),
            TextFormField(
              controller: _iconController,
              decoration: const InputDecoration(labelText: 'Icon code or emoji'),
            ),
            TextFormField(
              controller: _colorController,
              decoration: const InputDecoration(labelText: 'Color hex (optional)'),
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
              final category = Category(
                id: widget.category?.id,
                name: _nameController.text.trim(),
                icon: _iconController.text.trim().isEmpty ? null : _iconController.text.trim(),
                color: _colorController.text.trim().isEmpty ? null : _colorController.text.trim(),
              );
              widget.onSave(category);
              Navigator.pop(context);
            }
          },
          child: const Text('Save'),
        )
      ],
    );
  }
}
