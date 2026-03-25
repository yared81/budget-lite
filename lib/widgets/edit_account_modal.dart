import 'package:flutter/material.dart';
import '../models/account.dart';
import 'core_widgets.dart';
import 'bottom_sheet.dart';
import 'select_color.dart';
import 'input_widgets.dart';

class EditAccountModal extends StatefulWidget {
  final Account? account;
  final void Function(Account) onSave;

  const EditAccountModal({
    Key? key,
    this.account,
    required this.onSave,
  }) : super(key: key);

  @override
  State<EditAccountModal> createState() => _EditAccountModalState();
}

class _EditAccountModalState extends State<EditAccountModal> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _balanceController;
  Color? _selectedColor;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.account?.name ?? '');
    _balanceController = TextEditingController(
        text: (widget.account != null
            ? widget.account!.balance.toStringAsFixed(0)
            : '0'));

    if (widget.account?.color != null) {
      try {
        _selectedColor =
            Color(int.parse(widget.account!.color!.replaceFirst('0x', '0xFF')));
      } catch (e) {
        _selectedColor = Colors.blue;
      }
    } else {
      _selectedColor = Colors.blue;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.account != null;

    return PopupFramework(
      title: isEditing ? 'Edit Account' : 'Add Account',
      icon: isEditing
          ? Icons.account_balance_wallet_rounded
          : Icons.add_card_rounded,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Name input
            AppTextInput(
              controller: _nameController,
              label: 'Account Name',
              hint: 'e.g. Main Bank',
              icon: Icons.label_rounded,
              validator: (v) => v == null || v.isEmpty ? 'Name required' : null,
            ),
            const SizedBox(height: 16),

            // Balance input
            AppTextInput(
              controller: _balanceController,
              label: 'Initial Balance',
              hint: '0',
              icon: Icons.attach_money_rounded,
              keyboardType: TextInputType.number,
              validator: (v) => v == null || double.tryParse(v.trim()) == null
                  ? 'Valid balance required'
                  : null,
            ),
            const SizedBox(height: 20),

            // Color selector
            const TextFont(
              text: 'Account Color',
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
              label: isEditing ? 'Save Changes' : 'Create Account',
              icon: isEditing ? Icons.check_rounded : Icons.add_rounded,
              onTap: _save,
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final account = Account(
        id: widget.account?.id,
        name: _nameController.text.trim(),
        balance: double.parse(_balanceController.text.trim()),
        color: _selectedColor != null
            ? '0x${_selectedColor!.value.toRadixString(16).padLeft(8, '0').toUpperCase()}'
            : null,
      );
      widget.onSave(account);
      Navigator.pop(context);
    }
  }
}
