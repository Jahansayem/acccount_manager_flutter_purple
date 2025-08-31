import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:account_manager/domain/repositories/account_repository.dart';
import 'package:account_manager/domain/usecases/delete_customer_usecase.dart';

import 'package:account_manager/test/unit/domain/repositories/mock_account_repository.mocks.dart';

void main() {
  group('DeleteCustomerUseCase', () {
    late DeleteCustomerUseCase deleteCustomerUseCase;
    late MockAccountRepository mockAccountRepository;

    setUp(() {
      mockAccountRepository = MockAccountRepository();
      deleteCustomerUseCase = DeleteCustomerUseCase(mockAccountRepository);
    });

    const tCustomerId = '1';

    test('should call removeCustomer on the repository', () async {
      // Arrange
      when(mockAccountRepository.removeCustomer(tCustomerId))
          .thenAnswer((_) async => Future.value());

      // Act
      await deleteCustomerUseCase(tCustomerId);

      // Assert
      verify(mockAccountRepository.removeCustomer(tCustomerId)).called(1);
      verifyNoMoreInteractions(mockAccountRepository);
    });

    test('should throw an exception if repository call fails', () async {
      // Arrange
      when(mockAccountRepository.removeCustomer(tCustomerId))
          .thenThrow(Exception('Failed to delete customer'));

      // Act & Assert
      expect(
        () => deleteCustomerUseCase(tCustomerId),
        throwsA(isA<Exception>()),
      );
      verify(mockAccountRepository.removeCustomer(tCustomerId)).called(1);
      verifyNoMoreInteractions(mockAccountRepository);
    });
  });
}


