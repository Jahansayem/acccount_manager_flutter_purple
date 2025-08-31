import 'package:account_manager/domain/entities/account_entity.dart';
import 'package:account_manager/domain/repositories/account_repository.dart';
import 'package:account_manager/core/constants/enums.dart';

/// Use case for retrieving accounts with various filters and sorting options
class GetAccountsUseCase {
  /// Creates a get accounts use case
  const GetAccountsUseCase(this._accountRepository);

  final AccountRepository _accountRepository;

  /// Get all accounts for the current user
  Future<List<AccountEntity>> call() async {
    return await _accountRepository.getAccounts();
  }

  /// Get accounts filtered by type
  Future<List<AccountEntity>> getByType(AccountType type) async {
    return await _accountRepository.getAccountsByType(type);
  }

  /// Get accounts filtered by status
  Future<List<AccountEntity>> getByStatus(AccountStatus status) async {
    return await _accountRepository.getAccountsByStatus(status);
  }

  /// Get accounts expiring within specified days
  Future<List<AccountEntity>> getExpiring(int withinDays) async {
    if (withinDays < 0) {
      throw ArgumentError('Days must be non-negative');
    }
    return await _accountRepository.getExpiringAccounts(withinDays);
  }

  /// Get accounts sorted by expiry date (earliest first)
  Future<List<AccountEntity>> getSortedByExpiry() async {
    return await _accountRepository.getAccountsSortedByExpiry();
  }

  /// Search accounts by email or platform name
  Future<List<AccountEntity>> search(String query) async {
    if (query.trim().isEmpty) {
      return await call(); // Return all accounts if query is empty
    }
    return await _accountRepository.searchAccounts(query.trim());
  }

  /// Get accounts with priority sorting (expired first, then expiring soon, then active)
  Future<List<AccountEntity>> getWithPrioritySorting() async {
    final accounts = await _accountRepository.getAccounts();
    
    // Sort by expiry priority, then by expiry date
    accounts.sort((a, b) {
      // First sort by priority (expired > expiring soon > active)
      final priorityComparison = _comparePriority(a.expiryPriority, b.expiryPriority);
      if (priorityComparison != 0) return priorityComparison;
      
      // Then sort by expiry date (earliest first)
      return a.expiryDate.compareTo(b.expiryDate);
    });
    
    return accounts;
  }

  /// Get account statistics
  Future<AccountStatistics> getStatistics() async {
    final accounts = await _accountRepository.getAccounts();
    
    int totalAccounts = accounts.length;
    int privateAccounts = 0;
    int sharedAccounts = 0;
    int activeAccounts = 0;
    int expiredAccounts = 0;
    int expiringSoonAccounts = 0;
    double totalValue = 0;
    
    for (final account in accounts) {
      // Count by type
      if (account.accountType == AccountType.private) {
        privateAccounts++;
      } else {
        sharedAccounts++;
      }
      
      // Count by status
      if (account.status == AccountStatus.active) {
        activeAccounts++;
      }
      
      // Count by expiry priority
      switch (account.expiryPriority) {
        case ExpiryPriority.expired:
          expiredAccounts++;
          break;
        case ExpiryPriority.expiringSoon:
          expiringSoonAccounts++;
          break;
        case ExpiryPriority.active:
          break;
      }
      
      totalValue += account.totalAmount;
    }
    
    return AccountStatistics(
      totalAccounts: totalAccounts,
      privateAccounts: privateAccounts,
      sharedAccounts: sharedAccounts,
      activeAccounts: activeAccounts,
      expiredAccounts: expiredAccounts,
      expiringSoonAccounts: expiringSoonAccounts,
      totalValue: totalValue,
    );
  }

  int _comparePriority(ExpiryPriority a, ExpiryPriority b) {
    const priorityOrder = {
      ExpiryPriority.expired: 0,
      ExpiryPriority.expiringSoon: 1,
      ExpiryPriority.active: 2,
    };
    
    return priorityOrder[a]!.compareTo(priorityOrder[b]!);
  }
}

/// Statistics about accounts
class AccountStatistics {
  /// Creates account statistics
  const AccountStatistics({
    required this.totalAccounts,
    required this.privateAccounts,
    required this.sharedAccounts,
    required this.activeAccounts,
    required this.expiredAccounts,
    required this.expiringSoonAccounts,
    required this.totalValue,
  });

  /// Total number of accounts
  final int totalAccounts;

  /// Number of private accounts
  final int privateAccounts;

  /// Number of shared accounts
  final int sharedAccounts;

  /// Number of active accounts
  final int activeAccounts;

  /// Number of expired accounts
  final int expiredAccounts;

  /// Number of accounts expiring soon
  final int expiringSoonAccounts;

  /// Total value of all accounts
  final double totalValue;

  @override
  String toString() {
    return 'AccountStatistics(total: $totalAccounts, private: $privateAccounts, '
        'shared: $sharedAccounts, expired: $expiredAccounts, value: $totalValue)';
  }
}

