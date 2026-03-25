import 'package:flutter/material.dart';
import '../models/subscription.dart';

class EditSubscriptionModal extends StatefulWidget {
  final Subscription? subscription;
  final void Function(Subscription) onSave;

  const EditSubscriptionModal(
      {super.key, this.subscription, required this.onSave});

  @override
  State<EditSubscriptionModal> createState() => _EditSubscriptionModalState();
}

class _EditSubscriptionModalState extends State<EditSubscriptionModal> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _amountController;
  String _interval = 'Monthly';
  final List<String> _intervalOptions = ['Weekly', 'Monthly', 'Yearly'];

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.subscription?.name ?? '');
    _amountController = TextEditingController(
        text: widget.subscription != null
            ? widget.subscription!.amount.toString()
            : '0');
    if (widget.subscription?.interval != null &&
        _intervalOptions.contains(widget.subscription!.interval)) {
      _interval = widget.subscription!.interval;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.subscription == null
          ? 'Add Subscription'
          : 'Edit Subscription'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Name required' : null,
            ),
            TextFormField(
              controller: _amountController,
              decoration: const InputDecoration(labelText: 'Amount'),
              keyboardType: TextInputType.number,
              validator: (v) => v == null || double.tryParse(v.trim()) == null
                  ? 'Valid amount required'
                  : null,
            ),
            DropdownButtonFormField<String>(
              value: _interval,
              items: _intervalOptions
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) => setState(() => _interval = v!),
              decoration: const InputDecoration(labelText: 'Interval'),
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
              final sub = Subscription(
                id: widget.subscription?.id,
                name: _nameController.text.trim(),
                amount: double.parse(_amountController.text.trim()),
                interval: _interval,
              );
              widget.onSave(sub);
              Navigator.pop(context);
            }
          },
          child: const Text('Save'),
        )
      ],
    );
  }
}
