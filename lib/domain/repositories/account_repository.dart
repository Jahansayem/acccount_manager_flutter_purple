import 'package:account_manager/domain/entities/account_entity.dart';
import 'package:account_manager/domain/entities/customer_entity.dart';
import 'package:account_manager/core/constants/enums.dart';

/// Account repository interface defining the contract for account operations
abstract class AccountRepository {
  /// Get all accounts for the current user
  Future<List<AccountEntity>> getAccounts();

  /// Get account by ID
  Future<AccountEntity?> getAccountById(String id);

  /// Get accounts filtered by type
  Future<List<AccountEntity>> getAccountsByType(AccountType type);

  /// Get accounts filtered by status
  Future<List<AccountEntity>> getAccountsByStatus(AccountStatus status);

  /// Get accounts expiring within specified days
  Future<List<AccountEntity>> getExpiringAccounts(int withinDays);

  /// Create a new account
  Future<AccountEntity> createAccount(AccountEntity account);

  /// Update an existing account
  Future<AccountEntity> updateAccount(AccountEntity account);

  /// Delete an account
  Future<void> deleteAccount(String id);

  /// Get customers for a specific account
  Future<List<CustomerEntity>> getCustomersForAccount(String accountId);

  /// Add a customer to a shared account
  Future<void> createCustomer(CustomerEntity customer);

  /// Update a customer
  Future<void> updateCustomer(CustomerEntity customer);

  /// Remove a customer from an account
  Future<void> removeCustomer(String customerId, String accountId);

  /// Get available slot numbers for a shared account
  Future<List<int>> getAvailableSlots(String accountId);

  /// Check if an account has available slots
  Future<bool> hasAvailableSlots(String accountId);

  /// Get customer count for an account
  Future<int> getCustomerCount(String accountId);

  /// Search accounts by email or platform name
  Future<List<AccountEntity>> searchAccounts(String query);

  /// Get accounts sorted by expiry date
  Future<List<AccountEntity>> getAccountsSortedByExpiry();

  /// Stream of account changes for real-time updates
  Stream<List<AccountEntity>> watchAccounts();

  /// Stream of customer changes for a specific account
  Stream<List<CustomerEntity>> watchCustomersForAccount(String accountId);
}

/// Exception thrown when account operations fail
class AccountException implements Exception {
  /// Creates an account exception
  const AccountException(this.message, [this.code]);

  /// Human-readable error message
  final String message;

  /// Optional error code for programmatic handling
  final String? code;

  @override
  String toString() => 'AccountException: $message${code != null ? ' ($code)' : ''}';
}


