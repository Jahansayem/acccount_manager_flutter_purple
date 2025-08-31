import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:account_manager/domain/entities/customer_entity.dart';
import 'package:account_manager/domain/repositories/account_repository.dart';
import 'package:account_manager/domain/usecases/update_customer_usecase.dart';
import 'package:account_manager/core/constants/enums.dart';

import 'package:account_manager/test/unit/domain/repositories/mock_account_repository.mocks.dart';

void main() {
  group('UpdateCustomerUseCase', () {
    late UpdateCustomerUseCase updateCustomerUseCase;
    late MockAccountRepository mockAccountRepository;

    setUp(() {
      mockAccountRepository = MockAccountRepository();
      updateCustomerUseCase = UpdateCustomerUseCase(mockAccountRepository);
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

    test('should call updateCustomer on the repository', () async {
      // Arrange
      when(mockAccountRepository.updateCustomer(tCustomer))
          .thenAnswer((_) async => Future.value());

      // Act
      await updateCustomerUseCase(tCustomer);

      // Assert
      verify(mockAccountRepository.updateCustomer(tCustomer)).called(1);
      verifyNoMoreInteractions(mockAccountRepository);
    });

    test('should throw an exception if repository call fails', () async {
      // Arrange
      when(mockAccountRepository.updateCustomer(tCustomer))
          .thenThrow(Exception('Failed to update customer'));

      // Act & Assert
      expect(
        () => updateCustomerUseCase(tCustomer),
        throwsA(isA<Exception>()),
      );
      verify(mockAccountRepository.updateCustomer(tCustomer)).called(1);
      verifyNoMoreInteractions(mockAccountRepository);
    });
  });
}


