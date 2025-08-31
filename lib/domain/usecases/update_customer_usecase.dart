import 'package:account_manager/domain/entities/customer_entity.dart';
import 'package:account_manager/domain/repositories/account_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:account_manager/core/providers/providers.dart';

class UpdateCustomerUseCase {
  final AccountRepository repository;

  UpdateCustomerUseCase(this.repository);

  Future<void> call(CustomerEntity customer) async {
    return repository.updateCustomer(customer);
  }
}

final updateCustomerUseCaseProvider = Provider<UpdateCustomerUseCase>((ref) {
  return UpdateCustomerUseCase(ref.read(accountRepositoryProvider));
});

