import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:account_manager/presentation/providers/account_provider.dart';
import 'package:account_manager/domain/entities/customer_entity.dart';
import 'package:account_manager/core/constants/enums.dart';
import 'package:account_manager/presentation/pages/customers/customer_notes_page.dart';
import 'package:account_manager/core/utils/error_handler.dart';

class CustomerListPage extends ConsumerWidget {
  final String accountId;

  const CustomerListPage({super.key, required this.accountId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    print('👥 CUSTOMER_LIST: build() called for accountId: $accountId');
    
    final accountAsync = ref.watch(accountByIdProvider(accountId));
    final customersAsync = ref.watch(customerNotifierProvider(accountId));
    
    print('👥 CUSTOMER_LIST: Account async state: $accountAsync');
    print('👥 CUSTOMER_LIST: Customers async state: $customersAsync');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Customer Details'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              context.push(
                '/customers/create',
                extra: accountId,
              );
            },
          ),
        ],
      ),
      body: accountAsync.when(
        data: (account) {
          if (account == null) {
            return const Center(child: Text('Account not found.'));
          }

          return customersAsync.when(
            data: (customers) {
              print('👥 CUSTOMER_LIST: DATA state - received ${customers.length} customers');
              for (int i = 0; i < customers.length; i++) {
                final customer = customers[i];
                print('   [$i] ${customer.customerName} - Slot ${customer.slotNumber} - ${customer.customerEmail ?? 'no email'}');
              }
              
              final customerCount = customers.length;
              final maxSlots = account.maxCustomers;
              print('👥 CUSTOMER_LIST: Customer count: $customerCount, Max slots: $maxSlots');

              return Column(
                children: [
              // Account Info Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16.0),
                color: Colors.deepPurple.withOpacity(0.1),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 25,
                          backgroundColor: Colors.deepPurple.withOpacity(0.2),
                          child: Text(
                            account.email[0].toUpperCase(),
                            style: const TextStyle(
                              color: Colors.deepPurple,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                account.email,
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              if (account.platform != null)
                                Text(
                                  account.platform!.name,
                                  style: TextStyle(color: Colors.grey[600]),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatCard(
                          'Customers',
                          '$customerCount',
                          Icons.people,
                          Colors.blue,
                        ),
                        _buildStatCard(
                          'Available Slots',
                          '${maxSlots - customerCount}',
                          Icons.person_add,
                          Colors.green,
                        ),
                        _buildStatCard(
                          'Total Slots',
                          '$maxSlots',
                          Icons.group,
                          Colors.orange,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Customer List
              Expanded(
                child: customers.isEmpty
                    ? (() {
                        print('👥 CUSTOMER_LIST: Customers list is EMPTY - showing empty state');
                        return _buildEmptyState(context);
                      })()
                    : (() {
                        print('👥 CUSTOMER_LIST: Customers list has ${customers.length} items - showing ListView');
                        return ListView.builder(
                          padding: const EdgeInsets.all(16.0),
                          itemCount: customers.length,
                          itemBuilder: (context, index) {
                            final customer = customers[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12.0),
                              child: _buildCustomerCard(context, customer, ref),
                            );
                          },
                        );
                      })()
              ),
            ],
          );
            },
            loading: () {
              print('⏳ CUSTOMER_LIST: LOADING state - showing loading indicator');
              return const Center(child: CircularProgressIndicator());
            },
            error: (e, stackTrace) {
              print('❌ CUSTOMER_LIST: ERROR state - $e');
              print('❌ CUSTOMER_LIST: Stack trace: $stackTrace');
              return Center(child: Text('Failed to load customers: $e'));
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await context.push('/customers/create', extra: accountId);
          ref.read(customerNotifierProvider(accountId).notifier).refresh();
        },
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        child: const Icon(Icons.person_add),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerCard(BuildContext context, CustomerEntity customer, WidgetRef ref) {
    final theme = Theme.of(context);
    final isExpired = customer.isExpired;
    final isExpiringSoon = customer.isExpiringSoon;
    
    Color statusColor = Colors.green;
    if (isExpired) statusColor = Colors.red;
    else if (isExpiringSoon) statusColor = Colors.orange;

    Color paymentColor = Colors.green;
    switch (customer.paymentStatus) {
      case PaymentStatus.due:
        paymentColor = Colors.red;
        break;
      case PaymentStatus.partial:
        paymentColor = Colors.orange;
        break;
      case PaymentStatus.paid:
        paymentColor = Colors.green;
        break;
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _navigateToCustomerNotes(context, customer),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            // Customer Header
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.deepPurple.withOpacity(0.1),
                  child: Text(
                    'S${customer.slotNumber}',
                    style: const TextStyle(
                      color: Colors.deepPurple,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customer.customerName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (customer.customerEmail != null)
                        Text(
                          customer.customerEmail!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                    ],
                  ),
                ),
                // Payment Status Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: paymentColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    customer.paymentStatus.name.toUpperCase(),
                    style: TextStyle(
                      color: paymentColor,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                
                // Notes indicator
                const SizedBox(width: 8),
                Icon(
                  Icons.note_add,
                  size: 20,
                  color: Colors.grey[600],
                ),
                
                // Delete button
                const SizedBox(width: 4),
                IconButton(
                  onPressed: () => _showDeleteConfirmation(context, customer, ref),
                  icon: Icon(
                    Icons.delete_outline,
                    size: 20,
                    color: Theme.of(context).colorScheme.error.withOpacity(0.7),
                  ),
                  tooltip: 'Delete Customer',
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Details Row
            Row(
              children: [
                // Expiry Status
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.schedule, size: 14, color: statusColor),
                      const SizedBox(width: 4),
                      Text(
                        isExpired ? 'Expired' : '${customer.daysRemaining}d left',
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // Amount
                Text(
                  '${customer.amountPaid.toStringAsFixed(0)} BDT',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),

            if (customer.customerPhone != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.phone, size: 14, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    customer.customerPhone!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ],

            if (customer.notes != null && customer.notes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  customer.notes!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.grey[700],
                  ),
                ),
              ),
            ],
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToCustomerNotes(BuildContext context, CustomerEntity customer) {
    print('📝 CUSTOMER_LIST: Navigating to notes for customer: ${customer.customerName}');
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CustomerNotesPage(customer: customer),
      ),
    );
  }

  /// Show confirmation dialog for deleting a customer
  Future<void> _showDeleteConfirmation(BuildContext context, CustomerEntity customer, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Customer'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Are you sure you want to delete ${customer.customerName}?'),
            const SizedBox(height: 8),
            const Text(
              'This will permanently remove the customer and all their data. This action cannot be undone.',
              style: TextStyle(fontSize: 14, color: Colors.orange),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await _deleteCustomer(context, customer, ref);
    }
  }

  /// Delete the customer and handle UI updates
  Future<void> _deleteCustomer(BuildContext context, CustomerEntity customer, WidgetRef ref) async {
    try {
      print('🗑️ CUSTOMER_DELETE: Starting deletion for customer: ${customer.customerName}');
      
      // Show loading dialog
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text('Deleting customer...'),
            ],
          ),
        ),
      );

      // Delete the customer using the provider
      await ref.read(customerNotifierProvider(customer.accountId).notifier)
          .removeCustomer(customer.id, customer.accountId);

      print('✅ CUSTOMER_DELETE: Customer deleted successfully');

      if (context.mounted) {
        // Close loading dialog
        Navigator.of(context).pop();
        
        // Show success message
        ErrorHandler.showSuccess(context, '${customer.customerName} deleted successfully');
      }
    } catch (e) {
      print('❌ CUSTOMER_DELETE: Error deleting customer: $e');
      
      if (context.mounted) {
        // Close loading dialog
        Navigator.of(context).pop();
        
        // Show error message
        ErrorHandler.showError(context, e);
      }
    }
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.people_outline,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No customers yet',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your first customer to get started',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[500],
                ),
          ),
        ],
      ),
    );
  }

  // TODO: Replace with actual customer provider data
  List<CustomerEntity> _generateDummyCustomers(String accountId) {
    return [
      CustomerEntity(
        id: '1',
        accountId: accountId,
        customerName: 'John Doe',
        customerEmail: 'john@example.com',
        customerPhone: '+1234567890',
        purchaseDate: DateTime.now().subtract(const Duration(days: 15)),
        durationDays: 30,
        expiryDate: DateTime.now().add(const Duration(days: 15)),
        amountPaid: 500.0,
        paymentStatus: PaymentStatus.paid,
        notes: 'Premium customer',
        slotNumber: 1,
        renewalStatus: RenewalStatus.pending,
        renewalReminderSent: false,
        createdAt: DateTime.now().subtract(const Duration(days: 15)),
        updatedAt: DateTime.now(),
      ),
      CustomerEntity(
        id: '2',
        accountId: accountId,
        customerName: 'Jane Smith',
        customerEmail: 'jane@example.com',
        purchaseDate: DateTime.now().subtract(const Duration(days: 20)),
        durationDays: 30,
        expiryDate: DateTime.now().add(const Duration(days: 10)),
        amountPaid: 300.0,
        paymentStatus: PaymentStatus.partial,
        notes: null,
        slotNumber: 2,
        renewalStatus: RenewalStatus.pending,
        renewalReminderSent: true,
        createdAt: DateTime.now().subtract(const Duration(days: 20)),
        updatedAt: DateTime.now(),
      ),
    ];
  }
}
