import 'package:flutter/material.dart';
import '../models/account.dart';
import 'core_widgets.dart';
import '../colors.dart';
import '../utils/utils.dart';
import 'edit_account_modal.dart';
import '../db/db_helpers.dart';
import 'bottom_sheet.dart';

class HomePageWalletSwitcher extends StatelessWidget {
  const HomePageWalletSwitcher({
    super.key,
    required this.accounts,
    required this.transactionCounts,
    this.selectedAccountId,
    required this.onAccountSelected,
  });

  final List<Account> accounts;
  final Map<int, int> transactionCounts;
  final int? selectedAccountId;
  final Function(int?) onAccountSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 115,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: accounts.length + 2, // All Accounts + accounts + Add Account
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemBuilder: (context, index) {
          if (index == accounts.length + 1) {
            return _buildAddAccountTile(context);
          }

          final isAllAccounts = index == 0;
          final account = isAllAccounts ? null : accounts[index - 1];
          final isSelected = isAllAccounts
              ? selectedAccountId == null
              : selectedAccountId == account?.id;

          Color? accColor;
          if (isAllAccounts) {
            accColor = Theme.of(context).colorScheme.primary;
          } else if (account?.color != null) {
            try {
              accColor =
                  Color(int.parse(account!.color!.replaceFirst('0x', '0xFF')));
            } catch (e) {}
          } else if (account?.name == 'Main Wallet') {
            accColor = Colors.blue;
          }

          final borderColor = isSelected
              ? (accColor ?? Theme.of(context).colorScheme.primary)
              : Colors.transparent;

          final totalTxCount =
              transactionCounts.values.fold(0, (sum, count) => sum + count);
          final txCount = isAllAccounts
              ? totalTxCount
              : (transactionCounts[account?.id] ?? 0);

          return Padding(
            padding: const EdgeInsets.only(right: 10, bottom: 5),
            child: Tappable(
              onTap: () => onAccountSelected(account?.id),
              color: Colors.transparent,
              borderRadius: 20,
              inkColor: Colors.grey.withOpacity(0.1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 150,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? borderColor
                        : Theme.of(context)
                            .colorScheme
                            .outline
                            .withOpacity(0.12),
                    width: 2.2,
                  ),
                  boxShadow: [
                    if (isSelected)
                      BoxShadow(
                        color: borderColor.withOpacity(0.15),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: TextFont(
                            text:
                                isAllAccounts ? 'All Accounts' : account!.name,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (accColor != null)
                          Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: accColor,
                              shape: BoxShape.circle,
                            ),
                          )
                        else
                          Icon(
                            Icons.dashboard_rounded,
                            size: 16,
                            color: Theme.of(context)
                                .colorScheme
                                .primary
                                .withOpacity(0.7),
                          ),
                      ],
                    ),
                    if (!isAllAccounts) ...[
                      const SizedBox(height: 2),
                      TextFont(
                        text: formatAmount(account!.balance.abs()),
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        textColor: Theme.of(context).colorScheme.onSurface,
                      ),
                    ],
                    const SizedBox(height: 2),
                    TextFont(
                      text: '$txCount transaction${txCount == 1 ? '' : 's'}',
                      fontSize: 12,
                      textColor: AppColors.getTextLight(context),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAddAccountTile(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 12, bottom: 5),
      child: Tappable(
        onTap: () {
          openBottomSheet(
            context,
            child: EditAccountModal(
              onSave: (acc) async {
                await DBHelpers.insertAccount(acc);
              },
            ),
          );
        },
        color: Colors.transparent,
        borderRadius: 20,
        inkColor: Colors.grey.withOpacity(0.1),
        child: Container(
          width: 150,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Theme.of(context).colorScheme.outline.withOpacity(0.12),
              width: 2.2,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.format_list_bulleted_add,
                color: AppColors.getTextLight(context).withOpacity(0.5),
                size: 24,
              ),
              const SizedBox(height: 8),
              TextFont(
                text: 'Account',
                fontSize: 13,
                textColor: AppColors.getTextLight(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
