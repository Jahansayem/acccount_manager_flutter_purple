import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:account_manager/data/datasources/account_remote_datasource.dart';
import 'package:account_manager/data/repositories/account_repository_impl.dart';
import 'package:account_manager/domain/entities/account_entity.dart';
import 'package:account_manager/domain/entities/customer_entity.dart';
import 'package:account_manager/domain/entities/platform_entity.dart';
import 'package:account_manager/domain/repositories/account_repository.dart';
import 'package:account_manager/domain/usecases/create_account_usecase.dart';
import 'package:account_manager/domain/usecases/get_accounts_usecase.dart';
import 'package:account_manager/core/constants/enums.dart';
import 'package:account_manager/core/providers/providers.dart';

/// Provider for account remote data source
final accountRemoteDataSourceProvider =
    Provider<AccountRemoteDataSource>((ref) {
  return const SupabaseAccountRemoteDataSource();
});

/// Provider for account repository
final accountRepositoryProvider = Provider<AccountRepository>((ref) {
  final remoteDataSource = ref.watch(accountRemoteDataSourceProvider);
  final localDataSource = ref.watch(accountLocalDataSourceProvider);
  final customerLocalDataSource = ref.watch(customerLocalDataSourceProvider);
  return AccountRepositoryImpl(
      remoteDataSource, localDataSource, customerLocalDataSource);
});

/// Provider for create account use case
final createAccountUseCaseProvider = Provider<CreateAccountUseCase>((ref) {
  final repository = ref.watch(accountRepositoryProvider);
  return CreateAccountUseCase(repository);
});

/// Provider for get accounts use case
final getAccountsUseCaseProvider = Provider<GetAccountsUseCase>((ref) {
  final repository = ref.watch(accountRepositoryProvider);
  return GetAccountsUseCase(repository);
});

/// Provider for accounts stream
final accountsStreamProvider = StreamProvider<List<AccountEntity>>((ref) {
  final repository = ref.watch(accountRepositoryProvider);
  return repository.watchAccounts();
});

/// Provider for accounts list (async)
final accountsProvider = FutureProvider<List<AccountEntity>>((ref) {
  final useCase = ref.watch(getAccountsUseCaseProvider);
  return useCase();
});

/// Provider for accounts with priority sorting
final prioritySortedAccountsProvider =
    FutureProvider<List<AccountEntity>>((ref) {
  final useCase = ref.watch(getAccountsUseCaseProvider);
  return useCase.getWithPrioritySorting();
});

/// Provider for account statistics
final accountStatisticsProvider = FutureProvider<AccountStatistics>((ref) {
  final useCase = ref.watch(getAccountsUseCaseProvider);
  return useCase.getStatistics();
});

/// Provider for expiring accounts (within 7 days)
final expiringAccountsProvider = FutureProvider<List<AccountEntity>>((ref) {
  final useCase = ref.watch(getAccountsUseCaseProvider);
  return useCase.getExpiring(7);
});

/// Provider for specific account by ID
final accountByIdProvider =
    FutureProvider.family<AccountEntity?, String>((ref, id) {
  final repository = ref.watch(accountRepositoryProvider);
  return repository.getAccountById(id);
});

/// Provider for customers of a specific account
final customersForAccountProvider =
    FutureProvider.family<List<CustomerEntity>, String>((ref, accountId) {
  final repository = ref.watch(accountRepositoryProvider);
  return repository.getCustomersForAccount(accountId);
});

/// Provider for customers stream of a specific account
final customersStreamProvider =
    StreamProvider.family<List<CustomerEntity>, String>((ref, accountId) {
  final repository = ref.watch(accountRepositoryProvider);
  return repository.watchCustomersForAccount(accountId);
});

/// Provider for available slots in an account
final availableSlotsProvider =
    FutureProvider.family<List<int>, String>((ref, accountId) {
  final repository = ref.watch(accountRepositoryProvider);
  return repository.getAvailableSlots(accountId);
});

/// Account management notifier for handling account operations
class AccountNotifier extends StateNotifier<AsyncValue<List<AccountEntity>>> {
  /// Creates an account notifier
  AccountNotifier(this._ref) : super(const AsyncValue.loading()) {
    _loadAccounts();
  }

  final Ref _ref;

  AccountRepository get _repository => _ref.read(accountRepositoryProvider);
  CreateAccountUseCase get _createUseCase =>
      _ref.read(createAccountUseCaseProvider);
  GetAccountsUseCase get _getUseCase => _ref.read(getAccountsUseCaseProvider);

  Future<void> _loadAccounts() async {
    print('📱 LOAD_ACCOUNTS: Starting to load accounts...');
    try {
      final accounts = await _getUseCase();
      print('📱 LOAD_ACCOUNTS: Loaded ${accounts.length} accounts from repository');
      for (var account in accounts) {
        print('   - ${account.email} (${account.id}) - ${account.accountType}');
      }
      
      state = AsyncValue.data(accounts);
      print('✅ LOAD_ACCOUNTS: State updated successfully with ${accounts.length} accounts');
    } catch (error, stackTrace) {
      print('❌ LOAD_ACCOUNTS: Error loading accounts: $error');
      print('❌ LOAD_ACCOUNTS: StackTrace: $stackTrace');
      state = AsyncValue.error(error, stackTrace);
    }
  }

  /// Create a new account
  Future<void> createAccount({
    required String email,
    required AccountType accountType,
    required DateTime purchaseDate,
    required DateTime expiryDate,
    required double totalAmount,
    PlatformEntity? platform,
    String currency = 'BDT',
    int? maxCustomers,
    String? loginInstructions,
    String? notes,
  }) async {
    print('🔨 CREATE_ACCOUNT: Starting account creation...');
    print('🔨 CREATE_ACCOUNT: Email: $email, Type: $accountType, Platform: ${platform?.name}');
    print('🔨 CREATE_ACCOUNT: Amount: $totalAmount, Currency: $currency');
    
    try {
      print('🔨 CREATE_ACCOUNT: Calling createUseCase...');
      final createdAccount = await _createUseCase(
        email: email,
        accountType: accountType,
        purchaseDate: purchaseDate,
        expiryDate: expiryDate,
        totalAmount: totalAmount,
        platform: platform,
        currency: currency,
        maxCustomers: maxCustomers,
        loginInstructions: loginInstructions,
        notes: notes,
      );
      
      print('✅ CREATE_ACCOUNT: Account created successfully with ID: ${createdAccount.id}');
      print('✅ CREATE_ACCOUNT: Account details: ${createdAccount.toJson()}');

      // Reload accounts after creation
      print('🔄 CREATE_ACCOUNT: Reloading accounts list...');
      
      // Force state to loading before reloading
      state = const AsyncValue.loading();
      
      await _loadAccounts();
      
      print('✅ CREATE_ACCOUNT: Accounts reloaded. Current state has ${state.value?.length ?? 0} accounts');
      state.whenData((accounts) {
        print('✅ CREATE_ACCOUNT: Current accounts in state:');
        for (var account in accounts) {
          print('   - ${account.email} (${account.id})');
        }
      });
      
      // Force UI rebuild by invalidating the provider
      _ref.invalidateSelf();
    } catch (error, stackTrace) {
      print('❌ CREATE_ACCOUNT: Error during creation: $error');
      print('❌ CREATE_ACCOUNT: StackTrace: $stackTrace');
      state = AsyncValue.error(error, stackTrace);
    }
  }

  /// Update an existing account
  Future<void> updateAccount(AccountEntity account) async {
    try {
      await _repository.updateAccount(account);

      // Reload accounts after update
      await _loadAccounts();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  /// Delete an account
  Future<void> deleteAccount(String id) async {
    try {
      await _repository.deleteAccount(id);

      // Reload accounts after deletion
      await _loadAccounts();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  /// Search accounts
  Future<void> searchAccounts(String query) async {
    try {
      state = const AsyncValue.loading();
      final accounts = await _getUseCase.search(query);
      state = AsyncValue.data(accounts);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  /// Filter accounts by type
  Future<void> filterByType(AccountType type) async {
    try {
      state = const AsyncValue.loading();
      final accounts = await _getUseCase.getByType(type);
      state = AsyncValue.data(accounts);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  /// Filter accounts by status
  Future<void> filterByStatus(AccountStatus status) async {
    try {
      state = const AsyncValue.loading();
      final accounts = await _getUseCase.getByStatus(status);
      state = AsyncValue.data(accounts);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  /// Reset to show all accounts
  Future<void> resetFilter() async {
    await _loadAccounts();
  }

  /// Refresh accounts
  Future<void> refresh() async {
    print('🔄 PROVIDER_REFRESH: Manual refresh requested');
    state = const AsyncValue.loading();
    await _loadAccounts();
  }
}

/// Provider for account notifier
final accountNotifierProvider =
    StateNotifierProvider<AccountNotifier, AsyncValue<List<AccountEntity>>>(
        (ref) {
  return AccountNotifier(ref);
});

/// Customer management notifier for handling customer operations
class CustomerNotifier extends StateNotifier<AsyncValue<List<CustomerEntity>>> {
  /// Creates a customer notifier
  CustomerNotifier(this._ref, this._accountId)
      : super(const AsyncValue.loading()) {
    _loadCustomers();
  }

  final Ref _ref;
  final String _accountId;

  AccountRepository get _repository => _ref.read(accountRepositoryProvider);

  Future<void> _loadCustomers() async {
    try {
      final customers = await _repository.getCustomersForAccount(_accountId);
      state = AsyncValue.data(customers);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  /// Add a new customer
  Future<void> addCustomer(CustomerEntity customer) async {
    try {
      await _repository.createCustomer(customer);
      await _loadCustomers();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  /// Update a customer
  Future<void> updateCustomer(CustomerEntity customer) async {
    try {
      await _repository.updateCustomer(customer);
      await _loadCustomers();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  /// Remove a customer
  Future<void> removeCustomer(String customerId, String accountId) async {
    try {
      await _repository.removeCustomer(customerId, accountId);
      await _loadCustomers();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  /// Refresh customers
  Future<void> refresh() async {
    await _loadCustomers();
  }
}

/// Provider for customer notifier (family for different accounts)
final customerNotifierProvider = StateNotifierProvider.family<CustomerNotifier,
    AsyncValue<List<CustomerEntity>>, String>((ref, accountId) {
  return CustomerNotifier(ref, accountId);
});
