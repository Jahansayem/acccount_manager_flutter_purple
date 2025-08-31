import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:account_manager/domain/repositories/expense_repository.dart';
import 'package:account_manager/domain/usecases/delete_expense_usecase.dart';

class MockExpenseRepository extends Mock implements ExpenseRepository {}

void main() {
  late DeleteExpenseUseCase useCase;
  late MockExpenseRepository mockExpenseRepository;

  setUp(() {
    mockExpenseRepository = MockExpenseRepository();
    useCase = DeleteExpenseUseCase(mockExpenseRepository);
  });

  test('should delete an expense', () async {
    // arrange
    when(mockExpenseRepository.deleteExpense('1'))
        .thenAnswer((_) async => Future.value());

    // act
    await useCase('1');

    // assert
    verify(mockExpenseRepository.deleteExpense('1'));
    verifyNoMoreInteractions(mockExpenseRepository);
  });
}


