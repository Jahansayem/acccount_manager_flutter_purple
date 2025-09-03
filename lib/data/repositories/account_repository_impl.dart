import 'package:account_manager/data/datasources/account_remote_datasource.dart';
import 'package:account_manager/data/datasources/account_local_datasource.dart';
import 'package:account_manager/data/datasources/customer_local_datasource.dart';
import 'package:account_manager/domain/entities/account_entity.dart';
import 'package:account_manager/domain/entities/customer_entity.dart';
import 'package:account_manager/domain/repositories/account_repository.dart';
import 'package:account_manager/core/constants/enums.dart';
import 'package:account_manager/data/models/account_model.dart';
import 'package:account_manager/data/models/customer_model.dart';

/// Implementation of [AccountRepository] using remote and local data sources
class AccountRepositoryImpl implements AccountRepository {
  /// Creates an account repository implementation
  const AccountRepositoryImpl(this._remoteDataSource, this._localDataSource,
      this._customerLocalDataSource);

  final AccountRemoteDataSource _remoteDataSource;
  final AccountLocalDataSource _localDataSource;
  final CustomerLocalDataSource _customerLocalDataSource;

  @override
  Future<List<AccountEntity>> getAccounts() async {
    print('📋 REPO_GET: Starting repository getAccounts...');
    try {
      print('📋 REPO_GET: Fetching from remote datasource...');
      final remoteAccounts = await _remoteDataSource.getAccounts();
      print('📋 REPO_GET: Remote returned ${remoteAccounts.length} accounts');
      
      final accountEntities =
          remoteAccounts.map((model) => model.toEntity()).toList();
      print('📋 REPO_GET: Converted to ${accountEntities.length} entities');
      
      for (var account in accountEntities) {
        print('   - ${account.email} (${account.id}) - ${account.accountType}');
      }
      
      await _localDataSource.saveAccounts(accountEntities);
      print('✅ REPO_GET: Saved to local storage and returning entities');
      return accountEntities;
    } catch (e) {
      print('⚠️ REPO_GET: Remote fetch failed: $e');
      print('📋 REPO_GET: Falling back to local storage...');
      final localAccounts = await _localDataSource.getAccounts();
      print('📋 REPO_GET: Local storage returned ${localAccounts.length} accounts');
      return localAccounts;
    }
  }

  @override
  Future<AccountEntity?> getAccountById(String id) async {
    // First try local, then remote
    final accounts = await _localDataSource.getAccounts();
    AccountEntity? account;
    try {
      account = accounts.firstWhere((acc) => acc.id == id);
    } catch (e) {
      account = null;
    }
    if (account != null) return account;

    final accountModel = await _remoteDataSource.getAccountById(id);
    return accountModel?.toEntity();
  }

  @override
  Future<List<AccountEntity>> getAccountsByType(AccountType type) async {
    // This will always fetch from remote for now, consider local caching strategy later
    final accountModels = await _remoteDataSource.getAccountsByType(type);
    return accountModels.map((model) => model.toEntity()).toList();
  }

  @override
  Future<List<AccountEntity>> getAccountsByStatus(AccountStatus status) async {
    // This will always fetch from remote for now, consider local caching strategy later
    final accountModels = await _remoteDataSource.getAccountsByStatus(status);
    return accountModels.map((model) => model.toEntity()).toList();
  }

  @override
  Future<List<AccountEntity>> getExpiringAccounts(int withinDays) async {
    // This will always fetch from remote for now, consider local caching strategy later
    final accountModels =
        await _remoteDataSource.getExpiringAccounts(withinDays);
    return accountModels.map((model) => model.toEntity()).toList();
  }

  @override
  Future<AccountEntity> createAccount(AccountEntity account) async {
    print('🏪 REPO_CREATE: Starting repository createAccount...');
    print('🏪 REPO_CREATE: Input account: ${account.email} (ID: ${account.id})');
    
    final accountModel = AccountModel.fromEntity(account);
    print('🏪 REPO_CREATE: Converted to model, calling remote datasource...');
    
    final createdModel = await _remoteDataSource.createAccount(accountModel);
    print('✅ REPO_CREATE: Remote creation successful! Created ID: ${createdModel.id}');
    
    // After creating remotely, save to local
    print('🏪 REPO_CREATE: Saving to local storage...');
    final currentLocalAccounts = await _localDataSource.getAccounts();
    print('🏪 REPO_CREATE: Current local accounts: ${currentLocalAccounts.length}');
    
    await _localDataSource.saveAccounts(
        [...currentLocalAccounts, createdModel.toEntity()]);
    print('✅ REPO_CREATE: Saved to local storage successfully');
    
    final createdEntity = createdModel.toEntity();
    print('✅ REPO_CREATE: Returning created entity: ${createdEntity.email} (${createdEntity.id})');
    return createdEntity;
  }

  @override
  Future<AccountEntity> updateAccount(AccountEntity account) async {
    final accountModel = AccountModel.fromEntity(account);
    final updatedModel = await _remoteDataSource.updateAccount(accountModel);
    // After updating remotely, update local
    final currentAccounts = await _localDataSource.getAccounts();
    final updatedList = currentAccounts
        .map((acc) => acc.id == updatedModel.id ? updatedModel.toEntity() : acc)
        .toList();
    await _localDataSource.saveAccounts(updatedList);
    return updatedModel.toEntity();
  }

  @override
  Future<void> deleteAccount(String id) async {
    await _remoteDataSource.deleteAccount(id);
    // After deleting remotely, delete from local
    final currentAccounts = await _localDataSource.getAccounts();
    final updatedList = currentAccounts.where((acc) => acc.id != id).toList();
    await _localDataSource.saveAccounts(updatedList);
  }

  @override
  Future<List<CustomerEntity>> getCustomersForAccount(String accountId) async {
    print('👥 REPO_GET_CUSTOMERS: Starting getCustomersForAccount for accountId: $accountId');
    try {
      print('👥 REPO_GET_CUSTOMERS: Fetching from remote datasource...');
      final remoteCustomers =
          await _remoteDataSource.getCustomersForAccount(accountId);
      print('👥 REPO_GET_CUSTOMERS: Remote returned ${remoteCustomers.length} customers');
      
      final customerEntities =
          remoteCustomers.map((model) => model.toEntity()).toList();
      print('👥 REPO_GET_CUSTOMERS: Converted to ${customerEntities.length} entities');
      
      for (var customer in customerEntities) {
        print('   - ${customer.customerName} (${customer.id}) - Slot ${customer.slotNumber}');
      }
      
      await _customerLocalDataSource.saveCustomers(accountId, customerEntities);
      print('✅ REPO_GET_CUSTOMERS: Saved to local storage and returning entities');
      return customerEntities;
    } catch (e) {
      print('⚠️ REPO_GET_CUSTOMERS: Remote fetch failed: $e');
      print('👥 REPO_GET_CUSTOMERS: Falling back to local storage...');
      final localCustomers = await _customerLocalDataSource.getCustomers(accountId);
      print('👥 REPO_GET_CUSTOMERS: Local storage returned ${localCustomers.length} customers');
      return localCustomers;
    }
  }

  @override
  Future<void> createCustomer(CustomerEntity customer) async {
    print('🏪 REPO_CREATE_CUSTOMER: Starting createCustomer...');
    print('🏪 REPO_CREATE_CUSTOMER: Customer: ${customer.customerName} - Account: ${customer.accountId} - Slot: ${customer.slotNumber}');
    
    final customerModel = CustomerModel.fromEntity(customer);
    print('🏪 REPO_CREATE_CUSTOMER: Converted to model, calling remote datasource...');
    
    await _remoteDataSource.createCustomer(customerModel);
    print('✅ REPO_CREATE_CUSTOMER: Remote creation successful!');
    
    // After creating remotely, save to local
    print('🏪 REPO_CREATE_CUSTOMER: Saving to local storage...');
    final currentLocalCustomers = await _customerLocalDataSource.getCustomers(customer.accountId);
    print('🏪 REPO_CREATE_CUSTOMER: Current local customers: ${currentLocalCustomers.length}');
    
    await _customerLocalDataSource.saveCustomers(customer.accountId, [
      ...currentLocalCustomers,
      customer
    ]);
    print('✅ REPO_CREATE_CUSTOMER: Saved to local storage successfully');
  }

  @override
  Future<void> updateCustomer(CustomerEntity customer) async {
    final customerModel = CustomerModel.fromEntity(customer);
    await _remoteDataSource.updateCustomer(customerModel);
    final currentCustomers =
        await _customerLocalDataSource.getCustomers(customer.accountId);
    final updatedList = currentCustomers
        .map((cust) => cust.id == customer.id ? customer : cust)
        .toList();
    await _customerLocalDataSource.saveCustomers(
        customer.accountId, updatedList);
  }

  @override
  Future<void> removeCustomer(String customerId, String accountId) async {
    await _remoteDataSource.removeCustomer(customerId);
    final currentCustomers =
        await _customerLocalDataSource.getCustomers(accountId);
    final updatedList =
        currentCustomers.where((cust) => cust.id != customerId).toList();
    await _customerLocalDataSource.saveCustomers(accountId, updatedList);
  }

  @override
  Future<List<int>> getAvailableSlots(String accountId) async {
    return await _remoteDataSource.getAvailableSlots(accountId);
  }

  @override
  Future<bool> hasAvailableSlots(String accountId) async {
    final availableSlots = await _remoteDataSource.getAvailableSlots(accountId);
    return availableSlots.isNotEmpty;
  }

  @override
  Future<int> getCustomerCount(String accountId) async {
    return await _remoteDataSource.getCustomerCount(accountId);
  }

  @override
  Future<List<AccountEntity>> searchAccounts(String query) async {
    final accountModels = await _remoteDataSource.searchAccounts(query);
    return accountModels.map((model) => model.toEntity()).toList();
  }

  @override
  Future<List<AccountEntity>> getAccountsSortedByExpiry() async {
    final accountModels = await _remoteDataSource.getAccountsSortedByExpiry();
    return accountModels.map((model) => model.toEntity()).toList();
  }

  @override
  Stream<List<AccountEntity>> watchAccounts() {
    // This stream will only watch remote changes, consider combining with local changes later
    return _remoteDataSource
        .watchAccounts()
        .map((models) => models.map((model) => model.toEntity()).toList());
  }

  @override
  Stream<List<CustomerEntity>> watchCustomersForAccount(String accountId) {
    // This stream will only watch remote changes, consider combining with local changes later
    return _remoteDataSource
        .watchCustomersForAccount(accountId)
        .map((models) => models.map((model) => model.toEntity()).toList());
  }
}
