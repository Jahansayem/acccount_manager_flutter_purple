import 'package:account_manager/domain/repositories/account_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:account_manager/core/providers/providers.dart';

class DeleteCustomerUseCase {
  final AccountRepository repository;

  DeleteCustomerUseCase(this.repository);

  Future<void> call(String customerId) async {
    return repository.removeCustomer(customerId);
  }
}

final deleteCustomerUseCaseProvider = Provider<DeleteCustomerUseCase>((ref) {
  return DeleteCustomerUseCase(ref.read(accountRepositoryProvider));
});

