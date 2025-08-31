import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:account_manager/domain/entities/financial_record_entity.dart';
import 'package:account_manager/domain/usecases/get_total_income_usecase.dart';
import 'package:account_manager/domain/usecases/get_total_expenses_usecase.dart';
import 'package:account_manager/domain/usecases/get_expenses_by_category_usecase.dart';
import 'package:account_manager/domain/usecases/get_income_by_customer_usecase.dart';
import 'package:account_manager/domain/usecases/delete_financial_record_usecase.dart';
import 'package:account_manager/core/providers/providers.dart';

// Providers for use cases
final getTotalIncomeUseCaseProvider = Provider<GetTotalIncomeUseCase>((ref) {
  return GetTotalIncomeUseCase(ref.read(financialRecordRepositoryProvider));
});

final getTotalExpensesUseCaseProvider = Provider<GetTotalExpensesUseCase>((ref) {
  return GetTotalExpensesUseCase(ref.read(financialRecordRepositoryProvider));
});

final getExpensesByCategoryUseCaseProvider = Provider<GetExpensesByCategoryUseCase>((ref) {
  return GetExpensesByCategoryUseCase(ref.read(financialRecordRepositoryProvider));
});

final getIncomeByCustomerUseCaseProvider = Provider<GetIncomeByCustomerUseCase>((ref) {
  return GetIncomeByCustomerUseCase(ref.read(financialRecordRepositoryProvider));
});

final deleteFinancialRecordUseCaseProvider = Provider<DeleteFinancialRecordUseCase>((ref) {
  return DeleteFinancialRecordUseCase(ref.read(financialRecordRepositoryProvider));
});

// AsyncValue providers for UI consumption
final totalIncomeProvider = FutureProvider.autoDispose.family<double, ({DateTime? startDate, DateTime? endDate})>((ref, args) async {
  final userId = ref.watch(supabaseClientProvider).auth.currentUser?.id;
  if (userId == null) return 0.0;
  return ref.read(getTotalIncomeUseCaseProvider)(userId, startDate: args.startDate, endDate: args.endDate);
});

final totalExpensesProvider = FutureProvider.autoDispose.family<double, ({DateTime? startDate, DateTime? endDate})>((ref, args) async {
  final userId = ref.watch(supabaseClientProvider).auth.currentUser?.id;
  if (userId == null) return 0.0;
  return ref.read(getTotalExpensesUseCaseProvider)(userId, startDate: args.startDate, endDate: args.endDate);
});

final expensesByCategoryProvider = FutureProvider.autoDispose.family<Map<String, double>, ({DateTime? startDate, DateTime? endDate})>((ref, args) async {
  final userId = ref.watch(supabaseClientProvider).auth.currentUser?.id;
  if (userId == null) return {};
  return ref.read(getExpensesByCategoryUseCaseProvider)(userId, startDate: args.startDate, endDate: args.endDate);
});

final incomeByCustomerProvider = FutureProvider.autoDispose.family<Map<String, double>, ({DateTime? startDate, DateTime? endDate})>((ref, args) async {
  final userId = ref.watch(supabaseClientProvider).auth.currentUser?.id;
  if (userId == null) return {};
  return ref.read(getIncomeByCustomerUseCaseProvider)(userId, startDate: args.startDate, endDate: args.endDate);
});

// Notifier for financial records (if needed for CUD operations)
class FinancialRecordNotifier extends StateNotifier<AsyncValue<List<FinancialRecordEntity>>> {
  final Ref ref;
  FinancialRecordNotifier(this.ref) : super(const AsyncValue.data([]));

  Future<void> deleteFinancialRecord(String recordId, String userId) async {
    state = const AsyncValue.loading();
    try {
      await ref.read(deleteFinancialRecordUseCaseProvider)(recordId, userId);
      state = AsyncValue.data(state.value!.where((record) => record.id != recordId).toList());
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final financialRecordNotifierProvider = StateNotifierProvider<FinancialRecordNotifier, AsyncValue<List<FinancialRecordEntity>>>((ref) {
  return FinancialRecordNotifier(ref);
});


