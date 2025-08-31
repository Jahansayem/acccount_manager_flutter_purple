import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:account_manager/domain/entities/expense_entity.dart';
import 'package:account_manager/domain/repositories/expense_repository.dart';
import 'package:account_manager/domain/usecases/get_expenses_usecase.dart';

class MockExpenseRepository extends Mock implements ExpenseRepository {}

void main() {
  late GetExpensesUseCase useCase;
  late MockExpenseRepository mockExpenseRepository;

  setUp(() {
    mockExpenseRepository = MockExpenseRepository();
    useCase = GetExpensesUseCase(mockExpenseRepository);
  });

  final tExpense = ExpenseEntity(
    id: '1',
    accountId: 'acc1',
    description: 'Groceries',
    amount: 50.0,
    date: DateTime(2024, 1, 1),
    category: 'Food',
  );

  final tExpenses = [tExpense];

  test('should get a list of expenses for an account', () async {
    // arrange
    when(mockExpenseRepository.getExpenses('acc1'))
        .thenAnswer((_) async => tExpenses);

    // act
    final result = await useCase('acc1');

    // assert
    expect(result, tExpenses);
    verify(mockExpenseRepository.getExpenses('acc1'));
    verifyNoMoreInteractions(mockExpenseRepository);
  });
}


