import 'package:flutter/material.dart';
import 'package:account_manager/core/constants/enums.dart';

/// Filter chips widget for filtering accounts by type and status
class AccountFilterChips extends StatelessWidget {
  /// Creates account filter chips
  const AccountFilterChips({
    super.key,
    this.selectedType,
    this.selectedStatus,
    required this.onTypeSelected,
    required this.onStatusSelected,
  });

  /// Currently selected account type filter
  final AccountType? selectedType;

  /// Currently selected account status filter
  final AccountStatus? selectedStatus;

  /// Callback when account type filter is selected
  final void Function(AccountType? type) onTypeSelected;

  /// Callback when account status filter is selected
  final void Function(AccountStatus? status) onStatusSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            // Type Filters
            _buildFilterChip(
              label: 'All Types',
              isSelected: selectedType == null && selectedStatus == null,
              onSelected: (_) {
                onTypeSelected(null);
                onStatusSelected(null);
              },
            ),
            const SizedBox(width: 8),
            _buildFilterChip(
              label: 'Private',
              isSelected: selectedType == AccountType.private,
              onSelected: (_) => onTypeSelected(AccountType.private),
            ),
            const SizedBox(width: 8),
            _buildFilterChip(
              label: 'Shared',
              isSelected: selectedType == AccountType.shared,
              onSelected: (_) => onTypeSelected(AccountType.shared),
            ),
            
            const SizedBox(width: 16),
            Container(
              width: 1,
              height: 30,
              color: Colors.grey[300],
            ),
            const SizedBox(width: 16),
            
            // Status Filters
            _buildFilterChip(
              label: 'Active',
              isSelected: selectedStatus == AccountStatus.active,
              onSelected: (_) => onStatusSelected(AccountStatus.active),
            ),
            const SizedBox(width: 8),
            _buildFilterChip(
              label: 'Inactive',
              isSelected: selectedStatus == AccountStatus.inactive,
              onSelected: (_) => onStatusSelected(AccountStatus.inactive),
            ),
            const SizedBox(width: 8),
            _buildFilterChip(
              label: 'Suspended',
              isSelected: selectedStatus == AccountStatus.suspended,
              onSelected: (_) => onStatusSelected(AccountStatus.suspended),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required void Function(bool) onSelected,
  }) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: onSelected,
      selectedColor: Colors.deepPurple.withOpacity(0.2),
      checkmarkColor: Colors.deepPurple,
      backgroundColor: Colors.grey[100],
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isSelected ? Colors.deepPurple : Colors.grey[300]!,
        ),
      ),
      labelStyle: TextStyle(
        color: isSelected ? Colors.deepPurple : Colors.grey[700],
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }
}

