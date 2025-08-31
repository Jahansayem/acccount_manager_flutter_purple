import 'package:hive/hive.dart';

// part 'expense_entity.g.dart';

@HiveType(typeId: 7)
class ExpenseEntity extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String accountId;
  @HiveField(2)
  final String description;
  @HiveField(3)
  final double amount;
  @HiveField(4)
  final DateTime date;
  @HiveField(5)
  final String category;

  ExpenseEntity({
    required this.id,
    required this.accountId,
    required this.description,
    required this.amount,
    required this.date,
    required this.category,
  });
}
