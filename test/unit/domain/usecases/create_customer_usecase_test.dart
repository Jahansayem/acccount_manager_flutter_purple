import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:account_manager/domain/entities/customer_entity.dart';
import 'package:account_manager/domain/repositories/account_repository.dart';
import 'package:account_manager/domain/usecases/create_customer_usecase.dart';
import 'package:account_manager/core/constants/enums.dart';

import 'package:account_manager/test/unit/domain/repositories/mock_account_repository.mocks.dart';

void main() {
  group('CreateCustomerUseCase', () {
    late CreateCustomerUseCase createCustomerUseCase;
    late MockAccountRepository mockAccountRepository;

    setUp(() {
      mockAccountRepository = MockAccountRepository();
      createCustomerUseCase = CreateCustomerUseCase(mockAccountRepository);
    });

    final tCustomer = CustomerEntity(
      id: '1',
      accountId: 'account1',
      customerName: 'John Doe',
      customerEmail: 'john.doe@example.com',
      customerPhone: '1234567890',
      purchaseDate: DateTime.now(),
      durationDays: 30,
      expiryDate: DateTime.now().add(const Duration(days: 30)),
      amountPaid: 100.0,
      paymentStatus: PaymentStatus.paid,
      slotNumber: 1,
      renewalStatus: RenewalStatus.pending,
      renewalReminderSent: false,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    test('should call createCustomer on the repository', () async {
      // Arrange
      when(mockAccountRepository.createCustomer(tCustomer))
          .thenAnswer((_) async => Future.value());

      // Act
      await createCustomerUseCase(tCustomer);

      // Assert
      verify(mockAccountRepository.createCustomer(tCustomer)).called(1);
      verifyNoMoreInteractions(mockAccountRepository);
    });

    test('should throw an exception if repository call fails', () async {
      // Arrange
      when(mockAccountRepository.createCustomer(tCustomer))
          .thenThrow(Exception('Failed to create customer'));

      // Act & Assert
      expect(
        () => createCustomerUseCase(tCustomer),
        throwsA(isA<Exception>()),
      );
      verify(mockAccountRepository.createCustomer(tCustomer)).called(1);
      verifyNoMoreInteractions(mockAccountRepository);
    });
  });
}


