import 'package:flutter/material.dart';
import '../db/db_helpers.dart';
import '../models/subscription.dart';
import 'edit_subscription_modal.dart';

class SubscriptionsCrudTile extends StatefulWidget {
  const SubscriptionsCrudTile({super.key});

  @override
  State<SubscriptionsCrudTile> createState() => _SubscriptionsCrudTileState();
}

class _SubscriptionsCrudTileState extends State<SubscriptionsCrudTile> {
  List<Subscription> _subs = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    _subs = await DBHelpers.fetchSubscriptions();
    setState(() => _loading = false);
  }

  void _showEdit([Subscription? editing]) async {
    await showDialog(
      context: context,
      builder: (_) => EditSubscriptionModal(
        subscription: editing,
        onSave: (s) async {
          if (editing == null) {
            await DBHelpers.insertSubscription(s);
          } else {
            await DBHelpers.updateSubscription(s);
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
        title: const Text('Subscriptions'),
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
              : _subs.isEmpty
                  ? const ListTile(title: Text('No subscriptions'))
                  : Column(
                      children: _subs.map((s) => ListTile(
                        title: Text(s.name),
                        subtitle: Text('${s.amount.toStringAsFixed(2)} - ${s.interval}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () => _showEdit(s),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () async {
                                await DBHelpers.deleteSubscription(s.id!);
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
