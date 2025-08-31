import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:account_manager/presentation/providers/account_provider.dart';
import 'package:account_manager/domain/entities/customer_entity.dart';
import 'package:account_manager/core/constants/enums.dart';

class CustomerListPage extends ConsumerWidget {
  final String accountId;

  const CustomerListPage({super.key, required this.accountId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountAsync = ref.watch(accountByIdProvider(accountId));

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

          // TODO: Replace with actual customer data from provider
          final customers = _generateDummyCustomers(accountId);
          final customerCount = customers.length;
          final maxSlots = account.maxCustomers;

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
                    ? _buildEmptyState(context)
                    : ListView.builder(
                        padding: const EdgeInsets.all(16.0),
                        itemCount: customers.length,
                        itemBuilder: (context, index) {
                          final customer = customers[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: _buildCustomerCard(context, customer),
                          );
                        },
                      ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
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

  Widget _buildCustomerCard(BuildContext context, CustomerEntity customer) {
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
    );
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
