import 'package:account_manager/domain/entities/expense_entity.dart';

class ExpenseModel extends ExpenseEntity {
  ExpenseModel({
    required super.id,
    required super.accountId,
    required super.description,
    required super.amount,
    required super.date,
    required super.category,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseModel(
      id: json["id"],
      accountId: json["account_id"],
      description: json["description"],
      amount: (json["amount"] as num).toDouble(),
      date: DateTime.parse(json["date"]),
      category: json["category"],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "account_id": accountId,
      "description": description,
      "amount": amount,
      "date": date.toIso8601String(),
      "category": category,
    };
  }

  factory ExpenseModel.fromEntity(ExpenseEntity entity) {
    return ExpenseModel(
      id: entity.id,
      accountId: entity.accountId,
      description: entity.description,
      amount: entity.amount,
      date: entity.date,
      category: entity.category,
    );
  }
}
