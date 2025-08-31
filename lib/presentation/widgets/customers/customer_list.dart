import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:account_manager/domain/entities/customer_entity.dart';

class CustomerList extends ConsumerWidget {
  final List<CustomerEntity> customers;
  final Function(CustomerEntity) onEdit;
  final Function(CustomerEntity) onDelete;

  const CustomerList({
    super.key,
    required this.customers,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (customers.isEmpty) {
      return const Center(
        child: Text(
          'No customers added yet.',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      itemCount: customers.length,
      itemBuilder: (context, index) {
        final customer = customers[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  customer.customerName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text('Email: ${customer.customerEmail ?? 'N/A'}'),
                Text('Phone: ${customer.customerPhone ?? 'N/A'}'),
                Text('Payment Status: ${customer.paymentStatus.name}'),
                Text(
                    'Due Date: ${customer.expiryDate.toLocal().toIso8601String().split('T').first}'),
                Text('Amount: ${customer.amountPaid} BDT'),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => onEdit(customer),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => onDelete(customer),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
