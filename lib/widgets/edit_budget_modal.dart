import 'package:flutter/material.dart';
import '../models/budget.dart';
import '../models/category.dart';
import 'core_widgets.dart';
import 'bottom_sheet.dart';
import 'category_widgets.dart';
import 'select_color.dart';
import 'input_widgets.dart';

class EditBudgetModal extends StatefulWidget {
  final Budget? budget;
  final List<Category> categories;
  final void Function(Budget) onSave;

  const EditBudgetModal({
    Key? key,
    this.budget,
    required this.categories,
    required this.onSave,
  }) : super(key: key);

  @override
  State<EditBudgetModal> createState() => _EditBudgetModalState();
}

class _EditBudgetModalState extends State<EditBudgetModal> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _limitController;
  late TextEditingController _nameController;
  int? _categoryId;
  Color? _selectedColor;

  @override
  void initState() {
    super.initState();
    _categoryId = widget.budget?.categoryId;
    _limitController = TextEditingController(
        text: (widget.budget != null
            ? widget.budget!.amount.toStringAsFixed(0)
            : ''));
    _nameController = TextEditingController(text: widget.budget?.name ?? '');
    if (widget.budget?.color != null) {
      try {
        _selectedColor =
            Color(int.parse(widget.budget!.color!.replaceFirst('0x', '0xFF')));
      } catch (e) {
        _selectedColor = Colors.blue;
      }
    } else {
      _selectedColor = Colors.blue;
    }
  }

  @override
  void dispose() {
    _limitController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.budget != null;

    return PopupFramework(
      title: isEditing ? 'Edit Budget' : 'Add Budget',
      icon: isEditing ? Icons.edit_rounded : Icons.add_circle_rounded,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Name input
            AppTextInput(
              controller: _nameController,
              label: 'Budget Name',
              hint: 'e.g. Monthly Food',
              icon: Icons.label_rounded,
              validator: (v) => v == null || v.isEmpty ? 'Name required' : null,
            ),
            const SizedBox(height: 16),

            // Amount input
            AppTextInput(
              controller: _limitController,
              label: 'Limit Amount',
              hint: '0',
              icon: Icons.attach_money_rounded,
              keyboardType: TextInputType.number,
              validator: (v) => v == null || double.tryParse(v.trim()) == null
                  ? 'Valid limit required'
                  : null,
            ),
            const SizedBox(height: 20),

            // Category selector
            _buildCategorySelector(),
            const SizedBox(height: 20),

            // Color selector
            const TextFont(
              text: 'Budget Color',
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
            const SizedBox(height: 12),
            SelectColor(
              selectedColor: _selectedColor,
              setSelectedColor: (color) =>
                  setState(() => _selectedColor = color),
            ),
            const SizedBox(height: 24),

            // Save button
            AppButton(
              label: isEditing ? 'Save Changes' : 'Create Budget',
              icon: isEditing ? Icons.check_rounded : Icons.add_rounded,
              onTap: _save,
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySelector() {
    final category = widget.categories.firstWhere(
      (c) => c.id == _categoryId,
      orElse: () =>
          Category(id: null, name: 'Select Category', color: null, icon: null),
    );

    return Tappable(
      onTap: () async {
        final selected = await openCategorySelect(
          context,
          categories: widget.categories,
          selectedId: _categoryId,
        );
        if (selected != null) {
          setState(() {
            _categoryId = selected.id;
            if (_nameController.text.isEmpty) {
              _nameController.text = selected.name;
            }
          });
        }
      },
      color: Theme.of(context).colorScheme.secondaryContainer.withOpacity(0.5),
      borderRadius: 12,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            if (category.id != null)
              CategoryIcon(
                category: category,
                size: 28,
                padding: 8,
              )
            else
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.category_rounded,
                  color: Theme.of(context).colorScheme.outline,
                ),
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const TextFont(
                    text: 'Target Category',
                    fontSize: 12,
                  ),
                  const SizedBox(height: 2),
                  TextFont(
                    text: category.name,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_drop_down_rounded,
              size: 28,
              color: Theme.of(context).colorScheme.secondary,
            ),
          ],
        ),
      ),
    );
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final budget = Budget(
        id: widget.budget?.id,
        name: _nameController.text.trim(),
        categoryId: _categoryId,
        amount: double.parse(_limitController.text.trim()),
        color: _selectedColor != null
            ? '0x${_selectedColor!.value.toRadixString(16).padLeft(8, '0').toUpperCase()}'
            : null,
        startDate: widget.budget?.startDate,
        endDate: widget.budget?.endDate,
      );
      widget.onSave(budget);
      Navigator.pop(context);
    }
  }
}
