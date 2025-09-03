import 'package:account_manager/core/constants/enums.dart';
import 'package:account_manager/domain/entities/platform_entity.dart';
import 'package:hive/hive.dart';

// part 'account_entity.g.dart';

/// Account entity representing a business account in the domain layer
@HiveType(typeId: 5)
class AccountEntity extends HiveObject {
  /// Creates a new account entity
  AccountEntity({
    required this.id,
    required this.email,
    this.platform,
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
  });

  /// Unique identifier for the account
  @HiveField(0)
  final String id;

  /// Account email address
  @HiveField(1)
  final String email;

  /// Associated platform (optional)
  @HiveField(2)
  final PlatformEntity? platform;

  /// Type of account (private or shared)
  @HiveField(3)
  final AccountType accountType;

  /// Maximum customers allowed (for shared accounts)
  @HiveField(4)
  final int maxCustomers;

  /// When the account was purchased
  @HiveField(5)
  final DateTime purchaseDate;

  /// When the account expires
  @HiveField(6)
  final DateTime expiryDate;

  /// Total amount paid for the account
  @HiveField(7)
  final double totalAmount;

  /// Currency code (e.g., BDT, USD)
  @HiveField(8)
  final String currency;

  /// Current status of the account
  @HiveField(9)
  final AccountStatus status;

  /// Custom login instructions or credentials
  @HiveField(10)
  final String? loginInstructions;

  /// Additional notes about the account
  @HiveField(11)
  final String? notes;

  /// When the account record was created
  @HiveField(12)
  final DateTime? createdAt;

  /// When the account record was last updated
  @HiveField(13)
  final DateTime? updatedAt;

  /// Calculate days remaining until expiry
  int get daysRemaining {
    final now = DateTime.now();
    final difference = expiryDate.difference(now);
    return difference.inDays.clamp(0, double.infinity).toInt();
  }

  /// Check if account is expired
  bool get isExpired => DateTime.now().isAfter(expiryDate);

  /// Check if account is expiring soon (within 3 days)
  bool get isExpiringSoon => daysRemaining <= 3 && !isExpired;

  /// Get expiry priority for sorting/filtering
  ExpiryPriority get expiryPriority {
    if (isExpired) return ExpiryPriority.expired;
    if (isExpiringSoon) return ExpiryPriority.expiringSoon;
    return ExpiryPriority.active;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AccountEntity &&
        other.id == id &&
        other.email == email &&
        other.platform == platform &&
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
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      email,
      platform,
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
    );
  }

  @override
  String toString() {
    return 'AccountEntity(id: $id, email: $email, type: $accountType, '
        'status: $status, expiryDate: $expiryDate)';
  }

  /// Creates a copy of this account with updated fields
  AccountEntity copyWith({
    String? id,
    String? email,
    PlatformEntity? platform,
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
  }) {
    return AccountEntity(
      id: id ?? this.id,
      email: email ?? this.email,
      platform: platform ?? this.platform,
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
    );
  }

  /// Convert to JSON for serialization
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'platform': platform?.toJson(),
      'accountType': accountType.name,
      'maxCustomers': maxCustomers,
      'purchaseDate': purchaseDate.toIso8601String(),
      'expiryDate': expiryDate.toIso8601String(),
      'totalAmount': totalAmount,
      'currency': currency,
      'status': status.name,
      'loginInstructions': loginInstructions,
      'notes': notes,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  /// Create from JSON for deserialization
  factory AccountEntity.fromJson(Map<String, dynamic> json) {
    return AccountEntity(
      id: json['id'] as String,
      email: json['email'] as String,
      platform: json['platform'] != null ? PlatformEntity.fromJson(json['platform']) : null,
      accountType: AccountType.values.firstWhere((e) => e.name == json['accountType']),
      maxCustomers: json['maxCustomers'] as int? ?? 8,
      purchaseDate: DateTime.parse(json['purchaseDate'] as String),
      expiryDate: DateTime.parse(json['expiryDate'] as String),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'BDT',
      status: AccountStatus.values.firstWhere((e) => e.name == json['status']),
      loginInstructions: json['loginInstructions'] as String?,
      notes: json['notes'] as String?,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt'] as String) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt'] as String) : null,
    );
  }
}

/// Extension to add calculated total functionality
extension AccountEntityCalculations on AccountEntity {
  /// Get calculated total amount from customers (to be used with provider)
  /// This is just a marker - actual calculation is done in calculatedTotalAmountProvider
  double get calculatedTotalAmount => totalAmount; // Fallback to stored value
}
