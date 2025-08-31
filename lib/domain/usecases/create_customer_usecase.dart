import 'package:account_manager/domain/entities/customer_entity.dart';
import 'package:account_manager/domain/repositories/account_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:account_manager/core/providers/providers.dart';

class CreateCustomerUseCase {
  final AccountRepository repository;

  CreateCustomerUseCase(this.repository);

  Future<void> call(CustomerEntity customer) async {
    return repository.createCustomer(customer);
  }
}

final createCustomerUseCaseProvider = Provider<CreateCustomerUseCase>((ref) {
  return CreateCustomerUseCase(ref.read(accountRepositoryProvider));
});

