import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:account_manager/domain/entities/account_entity.dart';
import 'package:account_manager/core/constants/enums.dart';

/// Card widget displaying account information
class AccountCard extends StatelessWidget {
  /// Creates an account card
  const AccountCard({
    super.key,
    required this.account,
    required this.onTap,
    this.onEdit,
    this.onDelete,
    this.filledSlots = 0,
    this.calculatedTotalAmount,
  });

  /// Account to display
  final AccountEntity account;

  /// Callback when card is tapped
  final VoidCallback onTap;

  /// Callback when edit is pressed
  final VoidCallback? onEdit;

  /// Callback when delete is pressed
  final VoidCallback? onDelete;

  /// Number of filled slots for shared accounts
  final int filledSlots;

  /// Calculated total amount from customers (optional, defaults to account.totalAmount)
  final double? calculatedTotalAmount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final expiryColor = _getExpiryColor();
    final statusColor = _getStatusColor();

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: expiryColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                children: [
                  // Platform Icon or Email Initial
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.deepPurple.withOpacity(0.1),
                    child: account.platform?.iconValue != null
                        ? Text(
                            account.platform!.iconValue!,
                            style: const TextStyle(fontSize: 20),
                          )
                        : Text(
                            account.email[0].toUpperCase(),
                            style: TextStyle(
                              color: Colors.deepPurple,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                  const SizedBox(width: 12),

                  // Email and Platform
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          account.email,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (account.platform != null)
                          Text(
                            account.platform!.name,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                          ),
                      ],
                    ),
                  ),

                  // Account Type Badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: account.accountType == AccountType.private
                          ? Colors.blue.withOpacity(0.1)
                          : Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      account.accountType == AccountType.private
                          ? 'Private'
                          : 'Shared',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: account.accountType == AccountType.private
                            ? Colors.blue[700]
                            : Colors.green[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Action Buttons Row
              if (onEdit != null ||
                  onDelete != null ||
                  account.loginInstructions != null)
                Row(
                  children: [
                    // Copy Instructions Button
                    if (account.loginInstructions != null)
                      IconButton(
                        onPressed: () => _copyToClipboard(
                            context, account.loginInstructions!),
                        icon: const Icon(Icons.copy),
                        iconSize: 20,
                        tooltip: 'Copy Instructions',
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.blue.withOpacity(0.1),
                          foregroundColor: Colors.blue,
                        ),
                      ),

                    const Spacer(),

                    // Edit Button
                    if (onEdit != null)
                      IconButton(
                        onPressed: onEdit,
                        icon: const Icon(Icons.edit),
                        iconSize: 20,
                        tooltip: 'Edit Account',
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.orange.withOpacity(0.1),
                          foregroundColor: Colors.orange,
                        ),
                      ),

                    // Delete Button
                    if (onDelete != null)
                      IconButton(
                        onPressed: onDelete,
                        icon: const Icon(Icons.delete),
                        iconSize: 20,
                        tooltip: 'Delete Account',
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.red.withOpacity(0.1),
                          foregroundColor: Colors.red,
                        ),
                      ),
                  ],
                ),

              if (onEdit != null ||
                  onDelete != null ||
                  account.loginInstructions != null)
                const SizedBox(height: 12),

              // Status and Expiry Row
              Row(
                children: [
                  // Status
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _getStatusText(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),

                  const Spacer(),

                  // Expiry Info
                  Row(
                    children: [
                      Icon(
                        Icons.schedule,
                        size: 16,
                        color: expiryColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _getExpiryText(),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: expiryColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Amount and Currency
              Row(
                children: [
                  Icon(
                    Icons.attach_money,
                    size: 16,
                    color: Colors.grey[600],
                  ),
                  Text(
                    '${(calculatedTotalAmount ?? account.totalAmount).toStringAsFixed(0)} ${account.currency}',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[700],
                    ),
                  ),

                  const Spacer(),

                  // Customer Count for Shared Accounts
                  if (account.accountType == AccountType.shared) ...[
                    Row(
                      children: [
                        Icon(
                          Icons.people,
                          size: 16,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$filledSlots/${account.maxCustomers} slots',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: filledSlots >= account.maxCustomers
                                ? Colors.red[600]
                                : Colors.grey[600],
                            fontWeight: filledSlots >= account.maxCustomers
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),

                    // Customer Added Time (if has customers)
                    if (filledSlots > 0) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 16,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Last customer: ${_getLastCustomerTime()}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getExpiryColor() {
    switch (account.expiryPriority) {
      case ExpiryPriority.expired:
        return Colors.red;
      case ExpiryPriority.expiringSoon:
        return Colors.orange;
      case ExpiryPriority.active:
        return Colors.green;
    }
  }

  Color _getStatusColor() {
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

  String _getExpiryText() {
    if (account.isExpired) {
      return 'Expired';
    } else if (account.isExpiringSoon) {
      return '${account.daysRemaining} days left';
    } else {
      return '${account.daysRemaining} days left';
    }
  }

  String _getStatusText() {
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

  String _getLastCustomerTime() {
    // For now, show relative time based on account creation/update
    final lastUpdate = account.updatedAt ?? account.createdAt ?? DateTime.now();
    final difference = DateTime.now().difference(lastUpdate);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  void _copyToClipboard(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Instructions copied to clipboard'),
        duration: Duration(seconds: 2),
      ),
    );
  }
}
