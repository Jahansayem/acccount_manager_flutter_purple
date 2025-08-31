import 'package:hive/hive.dart';
import 'package:account_manager/domain/entities/customer_entity.dart';

abstract class CustomerLocalDataSource {
  Future<List<CustomerEntity>> getCustomers(String accountId);
  Future<void> saveCustomers(String accountId, List<CustomerEntity> customers);
  Future<void> clearCustomers(String accountId);
}

class CustomerLocalDataSourceImpl implements CustomerLocalDataSource {
  final Box<CustomerEntity> customerBox;

  CustomerLocalDataSourceImpl(this.customerBox);

  @override
  Future<List<CustomerEntity>> getCustomers(String accountId) async {
    return customerBox.values.where((customer) => customer.accountId == accountId).toList();
  }

  @override
  Future<void> saveCustomers(String accountId, List<CustomerEntity> customers) async {
    // Remove existing customers for this account before adding new ones
    final keysToRemove = customerBox.values
        .where((customer) => customer.accountId == accountId)
        .map((customer) => customer.key)
        .toList();
    await customerBox.deleteAll(keysToRemove);

    await customerBox.addAll(customers);
  }

  @override
  Future<void> clearCustomers(String accountId) async {
    final keysToRemove = customerBox.values
        .where((customer) => customer.accountId == accountId)
        .map((customer) => customer.key)
        .toList();
    await customerBox.deleteAll(keysToRemove);
  }
}


