import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:account_manager/domain/entities/expense_entity.dart';
import 'package:account_manager/domain/repositories/expense_repository.dart';
import 'package:account_manager/domain/usecases/update_expense_usecase.dart';

class MockExpenseRepository extends Mock implements ExpenseRepository {}

void main() {
  late UpdateExpenseUseCase useCase;
  late MockExpenseRepository mockExpenseRepository;

  setUp(() {
    mockExpenseRepository = MockExpenseRepository();
    useCase = UpdateExpenseUseCase(mockExpenseRepository);
  });

  final tExpense = ExpenseEntity(
    id: '1',
    accountId: 'acc1',
    description: 'Groceries',
    amount: 50.0,
    date: DateTime(2024, 1, 1),
    category: 'Food',
  );

  test('should update an expense', () async {
    // arrange
    when(mockExpenseRepository.updateExpense(tExpense))
        .thenAnswer((_) async => Future.value());

    // act
    await useCase(tExpense);

    // assert
    verify(mockExpenseRepository.updateExpense(tExpense));
    verifyNoMoreInteractions(mockExpenseRepository);
  });
}


