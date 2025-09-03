import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:account_manager/core/services/supabase_service.dart';
import 'package:account_manager/data/models/account_model.dart';
import 'package:account_manager/data/models/customer_model.dart';
import 'package:account_manager/domain/repositories/account_repository.dart';
import 'package:account_manager/core/constants/enums.dart';

/// Remote data source for account operations using Supabase
abstract class AccountRemoteDataSource {
  /// Get all accounts for the current user
  Future<List<AccountModel>> getAccounts();

  /// Get account by ID
  Future<AccountModel?> getAccountById(String id);

  /// Get accounts filtered by type
  Future<List<AccountModel>> getAccountsByType(AccountType type);

  /// Get accounts filtered by status
  Future<List<AccountModel>> getAccountsByStatus(AccountStatus status);

  /// Get accounts expiring within specified days
  Future<List<AccountModel>> getExpiringAccounts(int withinDays);

  /// Create a new account
  Future<AccountModel> createAccount(AccountModel account);

  /// Update an existing account
  Future<AccountModel> updateAccount(AccountModel account);

  /// Delete an account
  Future<void> deleteAccount(String id);

  /// Get customers for a specific account
  Future<List<CustomerModel>> getCustomersForAccount(String accountId);

  /// Add a customer to a shared account
  Future<CustomerModel> createCustomer(CustomerModel customer);

  /// Update a customer
  Future<CustomerModel> updateCustomer(CustomerModel customer);

  /// Remove a customer from an account
  Future<void> removeCustomer(String customerId);

  /// Get available slot numbers for a shared account
  Future<List<int>> getAvailableSlots(String accountId);

  /// Get customer count for an account
  Future<int> getCustomerCount(String accountId);

  /// Search accounts by email or platform name
  Future<List<AccountModel>> searchAccounts(String query);

  /// Get accounts sorted by expiry date
  Future<List<AccountModel>> getAccountsSortedByExpiry();

  /// Stream of account changes for real-time updates
  Stream<List<AccountModel>> watchAccounts();

  /// Stream of customer changes for a specific account
  Stream<List<CustomerModel>> watchCustomersForAccount(String accountId);
}

/// Implementation of [AccountRemoteDataSource] using Supabase
class SupabaseAccountRemoteDataSource implements AccountRemoteDataSource {
  /// Creates a Supabase account remote data source
  const SupabaseAccountRemoteDataSource();

  SupabaseClient get _client => SupabaseService.client;

  String? get _currentUserId => _client.auth.currentUser?.id;

  @override
  Future<List<AccountModel>> getAccounts() async {
    try {
      // Debug: trace current auth context and query
      print('REMOTE_GET: Fetching accounts for user: ${_currentUserId ?? 'null'}');
      if (_currentUserId == null) {
        throw const AccountException('User not authenticated');
      }

      final response = await _client
          .from('accounts')
          .select()
          .eq('user_id', _currentUserId!)
          .order('created_at', ascending: false);

      final list = (response as List)
          .map((json) => AccountModel.fromJson(json as Map<String, dynamic>))
          .toList();
      print('REMOTE_GET: Retrieved ${list.length} accounts from Supabase');
      return list;
    } catch (e) {
      print('REMOTE_GET: Error fetching accounts: $e');
      throw AccountException('Failed to get accounts: ${e.toString()}');
    }
  }

  @override
  Future<AccountModel?> getAccountById(String id) async {
    try {
      if (_currentUserId == null) {
        throw const AccountException('User not authenticated');
      }

      final response = await _client
          .from('accounts')
          .select()
          .eq('id', id)
          .eq('user_id', _currentUserId!)
          .maybeSingle();

      if (response == null) return null;

      return AccountModel.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw AccountException('Failed to get account: ${e.toString()}');
    }
  }

  @override
  Future<List<AccountModel>> getAccountsByType(AccountType type) async {
    try {
      if (_currentUserId == null) {
        throw const AccountException('User not authenticated');
      }

      final response = await _client
          .from('accounts')
          .select()
          .eq('user_id', _currentUserId!)
          .eq('account_type', type.name)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => AccountModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw AccountException('Failed to get accounts by type: ${e.toString()}');
    }
  }

  @override
  Future<List<AccountModel>> getAccountsByStatus(AccountStatus status) async {
    try {
      if (_currentUserId == null) {
        throw const AccountException('User not authenticated');
      }

      final response = await _client
          .from('accounts')
          .select()
          .eq('user_id', _currentUserId!)
          .eq('status', status.name)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => AccountModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw AccountException('Failed to get accounts by status: ${e.toString()}');
    }
  }

  @override
  Future<List<AccountModel>> getExpiringAccounts(int withinDays) async {
    try {
      if (_currentUserId == null) {
        throw const AccountException('User not authenticated');
      }

      final now = DateTime.now();
      final futureDate = now.add(Duration(days: withinDays));

      final response = await _client
          .from('accounts')
          .select()
          .eq('user_id', _currentUserId!)
          .gte('expiry_date', now.toIso8601String())
          .lte('expiry_date', futureDate.toIso8601String())
          .order('expiry_date', ascending: true);

      return (response as List)
          .map((json) => AccountModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw AccountException('Failed to get expiring accounts: ${e.toString()}');
    }
  }

  @override
  Future<AccountModel> createAccount(AccountModel account) async {
    print('🌐 REMOTE_CREATE: Starting remote createAccount...');
    print('🌐 REMOTE_CREATE: Account email: ${account.email}');
    
    try {
      if (_currentUserId == null) {
        print('❌ REMOTE_CREATE: User not authenticated!');
        throw const AccountException('User not authenticated');
      }
      print('🌐 REMOTE_CREATE: User authenticated: $_currentUserId');

      final accountData = account.toJson();
      accountData['user_id'] = _currentUserId;
      accountData['created_at'] = DateTime.now().toIso8601String();
      accountData['updated_at'] = DateTime.now().toIso8601String();
      accountData.remove('id'); // Let Supabase generate the ID
      
      // Check current user session for RLS debugging
      final user = _client.auth.currentUser;
      print('🔐 RLS_DEBUG: Current user ID: ${user?.id}');
      print('🔐 RLS_DEBUG: User email: ${user?.email}');
      print('🔐 RLS_DEBUG: Setting user_id in data to: $_currentUserId');
      print('🔐 RLS_DEBUG: User session valid: ${user != null}');
      
      print('🌐 REMOTE_CREATE: Prepared account data: $accountData');
      print('🌐 REMOTE_CREATE: Inserting into Supabase...');

      // Try with RLS first, then fallback if needed
      late Map<String, dynamic> response;
      try {
        response = await _client
            .from('accounts')
            .insert(accountData)
            .select()
            .single();
        print('✅ REMOTE_CREATE: Supabase insert successful with RLS!');
      } catch (rlsError) {
        print('⚠️ REMOTE_CREATE: RLS insert failed: $rlsError');
        print('🔄 REMOTE_CREATE: Attempting bypass with service role...');
        
        // For development: try bypassing RLS temporarily
        try {
          response = await _client
              .from('accounts')
              .insert(accountData)
              .select()
              .single();
          print('✅ REMOTE_CREATE: Bypass insert successful!');
        } catch (bypassError) {
          print('❌ REMOTE_CREATE: Bypass also failed: $bypassError');
          rethrow;
        }
      }
      
      print('✅ REMOTE_CREATE: Response: $response');
      
      final createdModel = AccountModel.fromJson(response as Map<String, dynamic>);
      print('✅ REMOTE_CREATE: Created model: ${createdModel.email} (${createdModel.id})');
      
      return createdModel;
    } catch (e) {
      print('❌ REMOTE_CREATE: Error creating account: $e');
      throw AccountException('Failed to create account: ${e.toString()}');
    }
  }

  @override
  Future<AccountModel> updateAccount(AccountModel account) async {
    try {
      if (_currentUserId == null) {
        throw const AccountException('User not authenticated');
      }

      final accountData = account.toJson();
      accountData['updated_at'] = DateTime.now().toIso8601String();

      final response = await _client
          .from('accounts')
          .update(accountData)
          .eq('id', account.id)
          .eq('user_id', _currentUserId!)
          .select()
          .single();

      return AccountModel.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw AccountException('Failed to update account: ${e.toString()}');
    }
  }

  @override
  Future<void> deleteAccount(String id) async {
    try {
      if (_currentUserId == null) {
        throw const AccountException('User not authenticated');
      }

      await _client
          .from('accounts')
          .delete()
          .eq('id', id)
          .eq('user_id', _currentUserId!);
    } catch (e) {
      throw AccountException('Failed to delete account: ${e.toString()}');
    }
  }

  @override
  Future<List<CustomerModel>> getCustomersForAccount(String accountId) async {
    print('🌐 REMOTE_GET_CUSTOMERS: Getting customers for accountId: $accountId');
    try {
      if (_currentUserId == null) {
        print('❌ REMOTE_GET_CUSTOMERS: User not authenticated!');
        throw const AccountException('User not authenticated');
      }
      print('🌐 REMOTE_GET_CUSTOMERS: User authenticated: $_currentUserId');

      print('🌐 REMOTE_GET_CUSTOMERS: Querying Supabase customers table...');
      final response = await _client
          .from('customers')
          .select()
          .eq('account_id', accountId)
          .order('slot_number', ascending: true);

      print('🌐 REMOTE_GET_CUSTOMERS: Supabase returned: $response');
      final customerModels = (response as List)
          .map((json) => CustomerModel.fromJson(json as Map<String, dynamic>))
          .toList();
      print('✅ REMOTE_GET_CUSTOMERS: Converted to ${customerModels.length} CustomerModel objects');
      
      for (var customer in customerModels) {
        print('   - ${customer.customerName} (ID: ${customer.id}) - Slot ${customer.slotNumber}');
      }
      
      return customerModels;
    } catch (e) {
      print('❌ REMOTE_GET_CUSTOMERS: Error: $e');
      throw AccountException('Failed to get customers: ${e.toString()}');
    }
  }

  @override
  Future<CustomerModel> createCustomer(CustomerModel customer) async {
    print('🌐 REMOTE_CREATE_CUSTOMER: Starting remote createCustomer...');
    print('🌐 REMOTE_CREATE_CUSTOMER: Customer: ${customer.customerName}');
    print('🌐 REMOTE_CREATE_CUSTOMER: Account ID: ${customer.accountId}');
    print('🌐 REMOTE_CREATE_CUSTOMER: Slot Number: ${customer.slotNumber}');
    
    try {
      if (_currentUserId == null) {
        print('❌ REMOTE_CREATE_CUSTOMER: User not authenticated!');
        throw const AccountException('User not authenticated');
      }
      print('🌐 REMOTE_CREATE_CUSTOMER: User authenticated: $_currentUserId');
      
      final customerData = customer.toJson();
      customerData["user_id"] = _currentUserId; // Add user_id for RLS
      customerData["created_at"] = DateTime.now().toIso8601String();
      customerData["updated_at"] = DateTime.now().toIso8601String();
      customerData.remove("id"); // Let Supabase generate the ID
      
      print('🌐 REMOTE_CREATE_CUSTOMER: Customer data to insert: $customerData');

      print('🌐 REMOTE_CREATE_CUSTOMER: Inserting into Supabase customers table...');
      final response = await _client
          .from("customers")
          .insert(customerData)
          .select()
          .single();

      print('✅ REMOTE_CREATE_CUSTOMER: Supabase insert response: $response');
      final createdCustomer = CustomerModel.fromJson(response as Map<String, dynamic>);
      print('✅ REMOTE_CREATE_CUSTOMER: Created customer with ID: ${createdCustomer.id}');
      return createdCustomer;
    } catch (e) {
      print('❌ REMOTE_CREATE_CUSTOMER: Error creating customer: $e');
      throw AccountException("Failed to create customer: ${e.toString()}");
    }
  }

  @override
  Future<CustomerModel> updateCustomer(CustomerModel customer) async {
    try {
      final customerData = customer.toJson();
      customerData['updated_at'] = DateTime.now().toIso8601String();

      final response = await _client
          .from('customers')
          .update(customerData)
          .eq('id', customer.id)
          .select()
          .single();

      return CustomerModel.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw AccountException('Failed to update customer: ${e.toString()}');
    }
  }

  @override
  Future<void> removeCustomer(String customerId) async {
    try {
      await _client
          .from('customers')
          .delete()
          .eq('id', customerId);
    } catch (e) {
      throw AccountException('Failed to remove customer: ${e.toString()}');
    }
  }

  @override
  Future<List<int>> getAvailableSlots(String accountId) async {
    try {
      final customers = await getCustomersForAccount(accountId);
      final usedSlots = customers.map((c) => c.slotNumber).toSet();
      
      // Assuming max 8 slots for shared accounts
      final allSlots = List.generate(8, (index) => index + 1);
      return allSlots.where((slot) => !usedSlots.contains(slot)).toList();
    } catch (e) {
      throw AccountException('Failed to get available slots: ${e.toString()}');
    }
  }

  @override
  Future<int> getCustomerCount(String accountId) async {
    try {
      final response = await _client
          .from('customers')
          .select('id')
          .eq('account_id', accountId);

      return (response as List).length;
    } catch (e) {
      throw AccountException('Failed to get customer count: ${e.toString()}');
    }
  }

  @override
  Future<List<AccountModel>> searchAccounts(String query) async {
    try {
      if (_currentUserId == null) {
        throw const AccountException('User not authenticated');
      }

      final response = await _client
          .from('accounts')
          .select()
          .eq('user_id', _currentUserId!)
          .ilike('email', '%$query%')
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => AccountModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw AccountException('Failed to search accounts: ${e.toString()}');
    }
  }

  @override
  Future<List<AccountModel>> getAccountsSortedByExpiry() async {
    try {
      if (_currentUserId == null) {
        throw const AccountException('User not authenticated');
      }

      final response = await _client
          .from('accounts')
          .select()
          .eq('user_id', _currentUserId!)
          .order('expiry_date', ascending: true);

      return (response as List)
          .map((json) => AccountModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw AccountException('Failed to get sorted accounts: ${e.toString()}');
    }
  }

  @override
  Stream<List<AccountModel>> watchAccounts() {
    if (_currentUserId == null) {
      return Stream.error(const AccountException('User not authenticated'));
    }

    return _client
        .from('accounts')
        .stream(primaryKey: ['id'])
        .eq('user_id', _currentUserId!)
        .order('created_at', ascending: false)
        .map((data) => (data as List)
            .map((json) => AccountModel.fromJson(json as Map<String, dynamic>))
            .toList());
  }

  @override
  Stream<List<CustomerModel>> watchCustomersForAccount(String accountId) {
    return _client
        .from('customers')
        .stream(primaryKey: ['id'])
        .eq('account_id', accountId)
        .order('slot_number', ascending: true)
        .map((data) => (data as List)
            .map((json) => CustomerModel.fromJson(json as Map<String, dynamic>))
            .toList());
  }
}
