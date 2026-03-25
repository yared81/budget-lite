import 'package:flutter/material.dart';
import '../colors.dart';
import '../db/db_helpers.dart';
import '../models/account.dart';
import '../widgets/widgets.dart';
import 'summary_screen.dart';
import '../widgets/edit_account_modal.dart';
import '../utils/dummy_data.dart';

class MoreActionsScreen extends StatelessWidget {
  const MoreActionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: const TextFont(
          text: 'More',
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Summary Section (as a card)
          _buildSummaryCard(context),
          const SizedBox(height: 24),

          // Management Section
          SettingsHeader(title: 'Manage'),
          _buildManageSection(context),
          const SizedBox(height: 24),

          // App Info Section
          SettingsHeader(title: 'App'),
          _buildAppSection(context),
          const SizedBox(height: 24),

          // Debug Section
          if (true) ...[
            SettingsHeader(title: 'Debug'),
            _buildDebugSection(context),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context) {
    return Tappable(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const SummaryScreen()),
        );
      },
      color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
      borderRadius: 20,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.receipt_long_rounded,
                size: 28,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const TextFont(
                    text: 'Summary & Analytics',
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    maxLines: 1,
                  ),
                  const SizedBox(height: 2),
                  TextFont(
                    text: 'View spending insights',
                    fontSize: 13,
                    textColor: Theme.of(context).colorScheme.onSurfaceVariant,
                    maxLines: 1,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_rounded,
              color: Theme.of(context).colorScheme.primary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildManageSection(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.shadow.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          SettingsContainer(
            title: 'Accounts',
            description: 'Manage your bank accounts and wallets',
            icon: Icons.account_balance_wallet_rounded,
            showChevron: true,
            onTap: () => _openAccountsManager(context),
          ),
          const Divider(height: 1, indent: 60),
          SettingsContainer(
            title: 'Categories',
            description: 'View and manage spending categories',
            icon: Icons.category_rounded,
            showChevron: true,
            onTap: () => _openCategoriesManager(context),
          ),
          const Divider(height: 1, indent: 60),
          SettingsContainer(
            title: 'Budgets',
            description: 'Set up and track budgets',
            icon: Icons.savings_rounded,
            showChevron: true,
            onTap: () => _openBudgetsManager(context),
          ),
          const Divider(height: 1, indent: 60),
          SettingsContainer(
            title: 'Subscriptions',
            description: 'Track recurring payments',
            icon: Icons.autorenew_rounded,
            showChevron: true,
            onTap: () => _openSubscriptionsManager(context),
          ),
        ],
      ),
    );
  }

  Widget _buildAppSection(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.shadow.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          SettingsContainer(
            title: 'About',
            description: 'Budget Lite v1.0.0',
            icon: Icons.info_outline_rounded,
            onTap: () => _showAboutDialog(context),
          ),
        ],
      ),
    );
  }

  Widget _buildDebugSection(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.shadow.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          SettingsContainer(
            title: 'Insert Dummy Data',
            description: 'Generate realistic transactions for testing',
            icon: Icons.bug_report_rounded,
            onTap: () async {
              await DummyData.insertDummyData();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Dummy data inserted!')),
              );
            },
          ),
        ],
      ),
    );
  }

  void _openAccountsManager(BuildContext context) {
    openBottomSheet(
      context,
      child: const _AccountsManagerSheet(),
    );
  }

  void _openCategoriesManager(BuildContext context) {
    openBottomSheet(
      context,
      child: const _ComingSoonSheet(
        title: 'Categories',
        icon: Icons.category_rounded,
      ),
    );
  }

  void _openBudgetsManager(BuildContext context) {
    openBottomSheet(
      context,
      child: const _ComingSoonSheet(
        title: 'Budgets',
        icon: Icons.savings_rounded,
      ),
    );
  }

  void _openSubscriptionsManager(BuildContext context) {
    openBottomSheet(
      context,
      child: const _ComingSoonSheet(
        title: 'Subscriptions',
        icon: Icons.autorenew_rounded,
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    openBottomSheet(
      context,
      child: PopupFramework(
        title: 'About Budget Lite',
        icon: Icons.info_outline_rounded,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFont(
              text: 'A lightweight budgeting app',
              fontSize: 15,
              textColor: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            const TextFont(
              text: 'Version 1.0.0',
              fontSize: 14,
            ),
            const SizedBox(height: 8),
            TextFont(
              text: 'Built with Flutter',
              fontSize: 14,
              textColor: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountsManagerSheet extends StatefulWidget {
  const _AccountsManagerSheet();

  @override
  State<_AccountsManagerSheet> createState() => _AccountsManagerSheetState();
}

class _AccountsManagerSheetState extends State<_AccountsManagerSheet> {
  @override
  Widget build(BuildContext context) {
    return PopupFramework(
      title: 'Accounts',
      icon: Icons.account_balance_wallet_rounded,
      child: Column(
        children: [
          FutureBuilder(
            future: _loadAccounts(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final accounts = snapshot.data!;
              if (accounts.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.account_balance_wallet_outlined,
                        size: 48,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 12),
                      TextFont(
                        text: 'No accounts yet',
                        fontSize: 15,
                        textColor:
                            Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                );
              }
              return Column(
                children: accounts.map((acc) {
                  Color? accColor;
                  if (acc.color != null) {
                    try {
                      accColor = Color(
                          int.parse(acc.color!.replaceFirst('0x', '0xFF')));
                    } catch (e) {}
                  }

                  return SettingsContainer(
                    title: acc.name,
                    description: '\$${acc.balance.toStringAsFixed(2)}',
                    icon: Icons.account_balance_rounded,
                    iconColor: accColor,
                    onTap: () => _showEditAccountModal(acc),
                    showChevron: true,
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 16),
          AppButton(
            label: 'Add Account',
            icon: Icons.add_rounded,
            onTap: () => _showEditAccountModal(),
          ),
        ],
      ),
    );
  }

  Future<List<Account>> _loadAccounts() async {
    return await DBHelpers.fetchAccounts();
  }

  void _showEditAccountModal([Account? account]) {
    openBottomSheet(
      context,
      child: EditAccountModal(
        account: account,
        onSave: (newAcc) async {
          if (newAcc.id == null) {
            await DBHelpers.insertAccount(newAcc);
          } else {
            await DBHelpers.updateAccount(newAcc);
          }
          setState(() {});
        },
      ),
    );
  }
}

class _ComingSoonSheet extends StatelessWidget {
  const _ComingSoonSheet({
    required this.title,
    required this.icon,
  });

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return PopupFramework(
      title: title,
      icon: icon,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.construction_rounded,
              size: 64,
              color: AppColors.getTextLight(context),
            ),
            const SizedBox(height: 16),
            const TextFont(
              text: 'Coming Soon',
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
            const SizedBox(height: 8),
            TextFont(
              text: 'This feature is under development',
              fontSize: 14,
              textColor: AppColors.getTextLight(context),
            ),
          ],
        ),
      ),
    );
  }
}
