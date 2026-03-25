import 'package:flutter/material.dart';
import '../db/db_helpers.dart';
import '../models/account.dart';
import 'edit_account_modal.dart';

class AccountsCrudTile extends StatefulWidget {
  const AccountsCrudTile({super.key});

  @override
  State<AccountsCrudTile> createState() => _AccountsCrudTileState();
}

class _AccountsCrudTileState extends State<AccountsCrudTile> {
  List<Account> _accounts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    _accounts = await DBHelpers.fetchAccounts();
    setState(() => _loading = false);
  }

  void _showEdit([Account? editing]) async {
    await showDialog(
      context: context,
      builder: (_) => EditAccountModal(
        account: editing,
        onSave: (acc) async {
          if (editing == null) {
            await DBHelpers.insertAccount(acc);
          } else {
            await DBHelpers.updateAccount(acc);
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
        title: const Text('Accounts'),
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
              : _accounts.isEmpty
                  ? const ListTile(title: Text('No accounts yet'))
                  : Column(
                      children: _accounts.map((a) => ListTile(
                        title: Text(a.name),
                        subtitle: Text('Balance: ${a.balance.toStringAsFixed(2)}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () => _showEdit(a),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () async {
                                await DBHelpers.deleteAccount(a.id!);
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
