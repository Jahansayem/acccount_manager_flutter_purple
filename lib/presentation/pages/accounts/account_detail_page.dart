import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:account_manager/presentation/providers/account_provider.dart';
import 'package:account_manager/domain/entities/account_entity.dart';
import 'package:account_manager/core/constants/enums.dart';
import 'package:intl/intl.dart';

/// Account detail page displaying detailed information about an account
class AccountDetailPage extends ConsumerWidget {
  /// Creates an account detail page
  const AccountDetailPage({super.key, required this.accountId});

  /// ID of the account to display
  final String accountId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountAsync = ref.watch(accountByIdProvider(accountId));

    return accountAsync.when(
      data: (account) => Scaffold(
        appBar: AppBar(
          title: const Text('Account Details'),
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.white,
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                GoRouter.of(context).push(
                  '/accounts/edit',
                  extra: account,
                );
              },
              tooltip: 'Edit Account',
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text("Delete Account"),
                    content: Text(
                        "Are you sure you want to delete ${account?.email}?"),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text("Cancel"),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        child: const Text("Delete"),
                      ),
                    ],
                  ),
                );
                if (confirmed == true) {
                  await ref
                      .read(accountNotifierProvider.notifier)
                      .deleteAccount(account?.id ?? '');
                  if (context.mounted) {
                    GoRouter.of(context).pop();
                  }
                }
              },
              tooltip: "Delete Account",
            ),
          ],
        ),
        body: account == null
            ? const Center(child: Text('Account not found'))
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context, account),
                    const SizedBox(height: 24),
                    _buildInfoSection(context, account),
                    const SizedBox(height: 24),
                    if (account.accountType == AccountType.shared)
                      _buildCustomerPlaceholder(context, account),
                  ],
                ),
              ),
      ),
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stackTrace) => Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(child: Text('Error: ${error.toString()}')),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AccountEntity account) {
    final expiryColor = _getExpiryColor(account);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: Colors.deepPurple.withOpacity(0.1),
              child: account.platform?.iconData != null
                  ? Text(
                      account.platform!.iconData!,
                      style: const TextStyle(fontSize: 30),
                    )
                  : Text(
                      account.email[0].toUpperCase(),
                      style: TextStyle(
                        color: Colors.deepPurple,
                        fontWeight: FontWeight.bold,
                        fontSize: 24,
                      ),
                    ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    account.email,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (account.platform != null)
                    Text(
                      account.platform!.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _buildStatusChip(context, account),
            const SizedBox(width: 8),
            _buildTypeChip(context, account),
            const Spacer(),
            Icon(
              Icons.schedule,
              color: expiryColor,
              size: 20,
            ),
            const SizedBox(width: 4),
            Text(
              _getExpiryText(account),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: expiryColor,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInfoSection(BuildContext context, AccountEntity account) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'General Information',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const Divider(height: 24),
            _buildInfoRow(context, Icons.calendar_today, 'Purchase Date:',
                DateFormat('MMM dd, yyyy').format(account.purchaseDate)),
            _buildInfoRow(context, Icons.calendar_month, 'Expiry Date:',
                DateFormat('MMM dd, yyyy').format(account.expiryDate)),
            _buildInfoRow(context, Icons.money, 'Total Amount:',
                '${account.totalAmount.toStringAsFixed(2)} ${account.currency}'),
            if (account.loginInstructions != null &&
                account.loginInstructions!.isNotEmpty)
              _buildInfoRow(context, Icons.info_outline, 'Login Instructions:',
                  account.loginInstructions!),
            if (account.notes != null && account.notes!.isNotEmpty)
              _buildInfoRow(context, Icons.note, 'Notes:', account.notes!),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
      BuildContext context, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[700],
                  ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(BuildContext context, AccountEntity account) {
    final statusColor = _getStatusColor(account);
    return Chip(
      label: Text(
        _getStatusText(account),
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: statusColor,
              fontWeight: FontWeight.w500,
            ),
      ),
      backgroundColor: statusColor.withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: statusColor.withOpacity(0.3)),
      ),
    );
  }

  Widget _buildTypeChip(BuildContext context, AccountEntity account) {
    final typeColor =
        account.accountType == AccountType.private ? Colors.blue : Colors.green;
    return Chip(
      label: Text(
        account.accountType == AccountType.private ? 'Private' : 'Shared',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: typeColor,
              fontWeight: FontWeight.w500,
            ),
      ),
      backgroundColor: typeColor.withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: typeColor.withOpacity(0.3)),
      ),
    );
  }

  Color _getExpiryColor(AccountEntity account) {
    switch (account.expiryPriority) {
      case ExpiryPriority.expired:
        return Colors.red;
      case ExpiryPriority.expiringSoon:
        return Colors.orange;
      case ExpiryPriority.active:
        return Colors.green;
    }
  }

  String _getExpiryText(AccountEntity account) {
    if (account.isExpired) {
      return 'Expired';
    } else if (account.isExpiringSoon) {
      return '${account.daysRemaining} days left';
    } else {
      return '${account.daysRemaining} days left';
    }
  }

  Color _getStatusColor(AccountEntity account) {
    switch (account.status) {
      case AccountStatus.active:
        return Colors.green;
      case AccountStatus.inactive:
        return Colors.grey;
      case AccountStatus.suspended:
        return Colors.red;
      case AccountStatus.archived:
        return Colors.orange;
    }
  }

  String _getStatusText(AccountEntity account) {
    switch (account.status) {
      case AccountStatus.active:
        return 'Active';
      case AccountStatus.inactive:
        return 'Inactive';
      case AccountStatus.suspended:
        return 'Suspended';
      case AccountStatus.archived:
        return 'Archived';
    }
  }

  Widget _buildCustomerPlaceholder(
      BuildContext context, AccountEntity account) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Customers (0/${account.maxCustomers} slots)',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                TextButton(
                  onPressed: () {
                    GoRouter.of(context).push(
                      '/accounts/detail/customers',
                      extra: account.id,
                    );
                  },
                  child: const Text('Manage Customers'),
                ),
              ],
            ),
            const Divider(height: 24),
            const Text(
                'Customer management will be implemented with a separate customer provider'),
          ],
        ),
      ),
    );
  }
}
