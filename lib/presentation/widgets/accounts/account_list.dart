import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:account_manager/domain/entities/account_entity.dart';
import 'package:account_manager/presentation/widgets/accounts/account_card.dart';
import 'package:account_manager/presentation/providers/account_provider.dart';

/// Widget displaying a list of accounts
class AccountList extends ConsumerWidget {
  /// Creates an account list
  const AccountList({
    super.key,
    required this.accounts,
    required this.onAccountTap,
    this.onAccountEdit,
    this.onAccountDelete,
    this.getFilledSlots,
  });

  /// List of accounts to display
  final List<AccountEntity> accounts;

  /// Callback when an account is tapped
  final void Function(AccountEntity account) onAccountTap;

  /// Callback when an account is edited
  final void Function(AccountEntity account)? onAccountEdit;

  /// Callback when an account is deleted
  final void Function(AccountEntity account)? onAccountDelete;

  /// Function to get filled slots count for an account
  final int Function(AccountEntity account)? getFilledSlots;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RefreshIndicator(
      onRefresh: () async {
        // Refresh will be handled by the parent widget
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: accounts.length,
        itemBuilder: (context, index) {
          final account = accounts[index];
          final calculatedTotalAsync = ref.watch(calculatedTotalAmountProvider(account.id));
          
          return Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: AccountCard(
              account: account,
              onTap: () => onAccountTap(account),
              onEdit: onAccountEdit != null ? () => onAccountEdit!(account) : null,
              onDelete: onAccountDelete != null ? () => onAccountDelete!(account) : null,
              filledSlots: getFilledSlots?.call(account) ?? 0,
              calculatedTotalAmount: calculatedTotalAsync.whenOrNull(
                data: (total) => total,
              ),
            ),
          );
        },
      ),
    );
  }
}

