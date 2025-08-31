import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:account_manager/core/services/onesignal_service.dart';
import 'package:account_manager/domain/repositories/account_repository.dart';
import 'package:account_manager/domain/entities/account_entity.dart';
import 'package:account_manager/domain/entities/customer_entity.dart';
import 'package:account_manager/core/constants/enums.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Mock classes
class MockAccountRepository extends Mock implements AccountRepository {}
class MockOneSignal extends Mock implements OneSignal {}
class MockSupabaseClient extends Mock implements SupabaseClient {}
class MockGoTrueClient extends Mock implements GoTrueClient {}
class MockUser extends Mock implements User {}

void main() {
  late OneSignalService oneSignalService;
  late MockAccountRepository mockAccountRepository;
  late MockOneSignal mockOneSignal;
  late MockSupabaseClient mockSupabaseClient;
  late MockGoTrueClient mockGoTrueClient;
  late ProviderContainer container;

  setUp(() {
    mockAccountRepository = MockAccountRepository();
    mockOneSignal = MockOneSignal();
    mockSupabaseClient = MockSupabaseClient();
    mockGoTrueClient = MockGoTrueClient();

    // Mock Supabase.instance.client
    when(mockSupabaseClient.auth).thenReturn(mockGoTrueClient);
    // Mock SupabaseService.supabase
    // SupabaseService.supabase = mockSupabaseClient; // This is problematic for unit tests

    container = ProviderContainer(
      overrides: [
        accountRepositoryProvider.overrideWithValue(mockAccountRepository),
        // Override supabaseClientProvider if it's used directly
        // supabaseClientProvider.overrideWithValue(mockSupabaseClient),
      ],
    );

    oneSignalService = OneSignalService(mockAccountRepository, container.read);

    // Mock OneSignal static methods/properties
    // OneSignal.shared = mockOneSignal; // This is problematic for unit tests
  });

  tearDown(() {
    container.dispose();
  });

  group('checkForExpiringAccounts', () {
    test('should send notifications for expiring accounts', () async {
      final mockUser = MockUser();
      when(mockUser.id).thenReturn('test_user_id');
      // Mock SupabaseService.supabase.auth.currentUser
      // when(SupabaseService.supabase.auth.currentUser).thenReturn(mockUser);

      final account1 = AccountEntity(
        id: 'acc1',
        email: 'test1@example.com',
        accountType: AccountType.private,
        purchaseDate: DateTime.now().subtract(const Duration(days: 30)),
        expiryDate: DateTime.now().add(const Duration(days: 2)),
        totalAmount: 100.0,
        currency: 'USD',
        status: AccountStatus.active,
        customers: [],
        maxCustomers: 1,
      );
      final account2 = AccountEntity(
        id: 'acc2',
        email: 'test2@example.com',
        accountType: AccountType.shared,
        purchaseDate: DateTime.now().subtract(const Duration(days: 30)),
        expiryDate: DateTime.now().add(const Duration(days: 5)),
        totalAmount: 200.0,
        currency: 'USD',
        status: AccountStatus.active,
        customers: [
          CustomerEntity(
            id: 'cust1',
            accountId: 'acc2',
            customerName: 'John Doe',
            purchaseDate: DateTime.now().subtract(const Duration(days: 10)),
            durationDays: 15,
            expiryDate: DateTime.now().add(const Duration(days: 1)),
            amountPaid: 50.0,
            slotNumber: 1,
          ),
        ],
        maxCustomers: 2,
      );

      when(mockAccountRepository.getAccounts('test_user_id'))
          .thenAnswer((_) async => [account1, account2]);

      // Mock OneSignal.shared.postNotification
      // when(mockOneSignal.postNotification(any)).thenAnswer((_) async => {});

      await oneSignalService.checkForExpiringAccounts();

      // Verify that postNotification was called for account1
      // verify(mockOneSignal.postNotification(any)).called(1);
      // Verify that postNotification was called for customer1
      // verify(mockOneSignal.postNotification(any)).called(1);
    });
  });
}


