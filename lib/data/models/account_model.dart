import 'package:json_annotation/json_annotation.dart';
import 'package:account_manager/core/constants/enums.dart';
import 'package:account_manager/domain/entities/account_entity.dart';
import 'package:account_manager/domain/entities/platform_entity.dart';

// part 'account_model.g.dart';

/// Account model for data layer serialization/deserialization
@JsonSerializable()
class AccountModel {
  /// Creates an account model
  const AccountModel({
    required this.id,
    required this.email,
    this.platformId,
    required this.accountType,
    this.maxCustomers = 8,
    required this.purchaseDate,
    required this.expiryDate,
    required this.totalAmount,
    this.currency = 'BDT',
    this.status = AccountStatus.active,
    this.loginInstructions,
    this.notes,
    this.createdAt,
    this.updatedAt,
    this.userId,
  });

  /// Creates an account model from JSON
  factory AccountModel.fromJson(Map<String, dynamic> json) {
    return AccountModel(
      id: json['id'] as String,
      email: json['email'] as String,
      platformId: json['platform_id'] as String?,
      accountType: AccountType.values.firstWhere((e) => e.name == json['account_type']),
      maxCustomers: json['max_customers'] as int? ?? 8,
      purchaseDate: DateTime.parse(json['purchase_date'] as String),
      expiryDate: DateTime.parse(json['expiry_date'] as String),
      totalAmount: (json['total_amount'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'BDT',
      status: AccountStatus.values.firstWhere((e) => e.name == json['status']),
      loginInstructions: json['login_instructions'] as String?,
      notes: json['notes'] as String?,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at'] as String) : null,
      userId: json['user_id'] as String?,
    );
  }

  /// Creates an account model from an account entity
  factory AccountModel.fromEntity(AccountEntity entity) {
    return AccountModel(
      id: entity.id,
      email: entity.email,
      platformId: entity.platform?.id,
      accountType: entity.accountType,
      maxCustomers: entity.maxCustomers,
      purchaseDate: entity.purchaseDate,
      expiryDate: entity.expiryDate,
      totalAmount: entity.totalAmount,
      currency: entity.currency,
      status: entity.status,
      loginInstructions: entity.loginInstructions,
      notes: entity.notes,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  /// Unique identifier for the account
  final String id;

  /// Account email address
  final String email;

  /// Associated platform ID (foreign key)
  @JsonKey(name: 'platform_id')
  final String? platformId;

  /// Type of account (private or shared)
  @JsonKey(name: 'account_type')
  final AccountType accountType;

  /// Maximum customers allowed (for shared accounts)
  @JsonKey(name: 'max_customers')
  final int maxCustomers;

  /// When the account was purchased
  @JsonKey(name: 'purchase_date')
  final DateTime purchaseDate;

  /// When the account expires
  @JsonKey(name: 'expiry_date')
  final DateTime expiryDate;

  /// Total amount paid for the account
  @JsonKey(name: 'total_amount')
  final double totalAmount;

  /// Currency code (e.g., BDT, USD)
  final String currency;

  /// Current status of the account
  final AccountStatus status;

  /// Custom login instructions or credentials
  @JsonKey(name: 'login_instructions')
  final String? loginInstructions;

  /// Additional notes about the account
  final String? notes;

  /// When the account record was created
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  /// When the account record was last updated
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  /// User ID (foreign key)
  @JsonKey(name: 'user_id')
  final String? userId;

  /// Converts this model to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'platform_id': platformId,
      'account_type': accountType.name,
      'max_customers': maxCustomers,
      'purchase_date': purchaseDate.toIso8601String(),
      'expiry_date': expiryDate.toIso8601String(),
      'total_amount': totalAmount,
      'currency': currency,
      'status': status.name,
      'login_instructions': loginInstructions,
      'notes': notes,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'user_id': userId,
    };
  }

  /// Converts this model to a domain entity
  AccountEntity toEntity({PlatformEntity? platform}) {
    return AccountEntity(
      id: id,
      email: email,
      platform: platform,
      accountType: accountType,
      maxCustomers: maxCustomers,
      purchaseDate: purchaseDate,
      expiryDate: expiryDate,
      totalAmount: totalAmount,
      currency: currency,
      status: status,
      loginInstructions: loginInstructions,
      notes: notes,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AccountModel &&
        other.id == id &&
        other.email == email &&
        other.platformId == platformId &&
        other.accountType == accountType &&
        other.maxCustomers == maxCustomers &&
        other.purchaseDate == purchaseDate &&
        other.expiryDate == expiryDate &&
        other.totalAmount == totalAmount &&
        other.currency == currency &&
        other.status == status &&
        other.loginInstructions == loginInstructions &&
        other.notes == notes &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt &&
        other.userId == userId;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      email,
      platformId,
      accountType,
      maxCustomers,
      purchaseDate,
      expiryDate,
      totalAmount,
      currency,
      status,
      loginInstructions,
      notes,
      createdAt,
      updatedAt,
      userId,
    );
  }

  @override
  String toString() {
    return 'AccountModel(id: $id, email: $email, type: $accountType, '
        'status: $status)';
  }

  /// Creates a copy of this model with updated fields
  AccountModel copyWith({
    String? id,
    String? email,
    String? platformId,
    AccountType? accountType,
    int? maxCustomers,
    DateTime? purchaseDate,
    DateTime? expiryDate,
    double? totalAmount,
    String? currency,
    AccountStatus? status,
    String? loginInstructions,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? userId,
  }) {
    return AccountModel(
      id: id ?? this.id,
      email: email ?? this.email,
      platformId: platformId ?? this.platformId,
      accountType: accountType ?? this.accountType,
      maxCustomers: maxCustomers ?? this.maxCustomers,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      expiryDate: expiryDate ?? this.expiryDate,
      totalAmount: totalAmount ?? this.totalAmount,
      currency: currency ?? this.currency,
      status: status ?? this.status,
      loginInstructions: loginInstructions ?? this.loginInstructions,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      userId: userId ?? this.userId,
    );
  }
}
