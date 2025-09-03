import 'package:json_annotation/json_annotation.dart';
import 'package:account_manager/core/constants/enums.dart';
import 'package:account_manager/domain/entities/customer_entity.dart';

// part 'customer_model.g.dart';

/// Customer model for data layer serialization/deserialization
@JsonSerializable()
class CustomerModel {
  /// Creates a customer model
  const CustomerModel({
    required this.id,
    required this.accountId,
    required this.customerName,
    this.customerEmail,
    this.customerPhone,
    required this.purchaseDate,
    required this.durationDays,
    required this.expiryDate,
    required this.amountPaid,
    this.paymentStatus = PaymentStatus.due,
    this.notes,
    required this.slotNumber,
    this.renewalStatus = RenewalStatus.pending,
    this.renewalReminderSent = false,
    this.createdAt,
    this.updatedAt,
  });

  /// Creates a customer model from JSON
  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      id: json['id'] as String,
      accountId: json['account_id'] as String,
      customerName: json['customer_name'] as String,
      customerEmail: json['customer_email'] as String?,
      customerPhone: json['customer_phone'] as String?,
      purchaseDate: DateTime.parse(json['purchase_date'] as String),
      durationDays: json['duration_days'] as int,
      expiryDate: DateTime.parse(json['expiry_date'] as String),
      amountPaid: (json['amount_paid'] as num).toDouble(),
      paymentStatus: PaymentStatus.values.firstWhere((e) => e.name == json['payment_status']),
      notes: json['notes'] as String?,
      slotNumber: json['slot_number'] as int,
      renewalStatus: RenewalStatus.values.firstWhere((e) => e.name == json['renewal_status']),
      renewalReminderSent: json['renewal_reminder_sent'] as bool? ?? false,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at'] as String) : null,
      // Note: user_id field is ignored as it's not part of the domain model
      // It's handled at the database layer for RLS purposes
    );
  }

  /// Creates a customer model from a customer entity
  factory CustomerModel.fromEntity(CustomerEntity entity) {
    return CustomerModel(
      id: entity.id,
      accountId: entity.accountId,
      customerName: entity.customerName,
      customerEmail: entity.customerEmail,
      customerPhone: entity.customerPhone,
      purchaseDate: entity.purchaseDate,
      durationDays: entity.durationDays,
      expiryDate: entity.expiryDate,
      amountPaid: entity.amountPaid,
      paymentStatus: entity.paymentStatus,
      notes: entity.notes,
      slotNumber: entity.slotNumber,
      renewalStatus: entity.renewalStatus,
      renewalReminderSent: entity.renewalReminderSent,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  /// Unique identifier for the customer
  final String id;

  /// ID of the associated account
  @JsonKey(name: 'account_id')
  final String accountId;

  /// Customer's name
  @JsonKey(name: 'customer_name')
  final String customerName;

  /// Customer's email address (optional)
  @JsonKey(name: 'customer_email')
  final String? customerEmail;

  /// Customer's phone number (optional)
  @JsonKey(name: 'customer_phone')
  final String? customerPhone;

  /// When the customer purchased the subscription
  @JsonKey(name: 'purchase_date')
  final DateTime purchaseDate;

  /// Duration of subscription in days
  @JsonKey(name: 'duration_days')
  final int durationDays;

  /// When the customer's subscription expires
  @JsonKey(name: 'expiry_date')
  final DateTime expiryDate;

  /// Amount paid by the customer
  @JsonKey(name: 'amount_paid')
  final double amountPaid;

  /// Payment status
  @JsonKey(name: 'payment_status')
  final PaymentStatus paymentStatus;

  /// Additional notes about the customer
  final String? notes;

  /// Slot number in the shared account (1-8)
  @JsonKey(name: 'slot_number')
  final int slotNumber;

  /// Renewal status
  @JsonKey(name: 'renewal_status')
  final RenewalStatus renewalStatus;

  /// Whether renewal reminder has been sent
  @JsonKey(name: 'renewal_reminder_sent')
  final bool renewalReminderSent;

  /// When the customer record was created
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  /// When the customer record was last updated
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  /// Converts this model to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'account_id': accountId,
      'customer_name': customerName,
      'customer_email': customerEmail,
      'customer_phone': customerPhone,
      'purchase_date': purchaseDate.toIso8601String(),
      'duration_days': durationDays,
      'expiry_date': expiryDate.toIso8601String(),
      'amount_paid': amountPaid,
      'payment_status': paymentStatus.name,
      'notes': notes,
      'slot_number': slotNumber,
      'renewal_status': renewalStatus.name,
      'renewal_reminder_sent': renewalReminderSent,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Converts this model to a domain entity
  CustomerEntity toEntity() {
    return CustomerEntity(
      id: id,
      accountId: accountId,
      customerName: customerName,
      customerEmail: customerEmail,
      customerPhone: customerPhone,
      purchaseDate: purchaseDate,
      durationDays: durationDays,
      expiryDate: expiryDate,
      amountPaid: amountPaid,
      paymentStatus: paymentStatus,
      notes: notes,
      slotNumber: slotNumber,
      renewalStatus: renewalStatus,
      renewalReminderSent: renewalReminderSent,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CustomerModel &&
        other.id == id &&
        other.accountId == accountId &&
        other.customerName == customerName &&
        other.customerEmail == customerEmail &&
        other.customerPhone == customerPhone &&
        other.purchaseDate == purchaseDate &&
        other.durationDays == durationDays &&
        other.expiryDate == expiryDate &&
        other.amountPaid == amountPaid &&
        other.paymentStatus == paymentStatus &&
        other.notes == notes &&
        other.slotNumber == slotNumber &&
        other.renewalStatus == renewalStatus &&
        other.renewalReminderSent == renewalReminderSent &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      accountId,
      customerName,
      customerEmail,
      customerPhone,
      purchaseDate,
      durationDays,
      expiryDate,
      amountPaid,
      paymentStatus,
      notes,
      slotNumber,
      renewalStatus,
      renewalReminderSent,
      createdAt,
      updatedAt,
    );
  }

  @override
  String toString() {
    return 'CustomerModel(id: $id, name: $customerName, slot: $slotNumber, '
        'paymentStatus: $paymentStatus)';
  }

  /// Creates a copy of this model with updated fields
  CustomerModel copyWith({
    String? id,
    String? accountId,
    String? customerName,
    String? customerEmail,
    String? customerPhone,
    DateTime? purchaseDate,
    int? durationDays,
    DateTime? expiryDate,
    double? amountPaid,
    PaymentStatus? paymentStatus,
    String? notes,
    int? slotNumber,
    RenewalStatus? renewalStatus,
    bool? renewalReminderSent,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CustomerModel(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      customerName: customerName ?? this.customerName,
      customerEmail: customerEmail ?? this.customerEmail,
      customerPhone: customerPhone ?? this.customerPhone,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      durationDays: durationDays ?? this.durationDays,
      expiryDate: expiryDate ?? this.expiryDate,
      amountPaid: amountPaid ?? this.amountPaid,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      notes: notes ?? this.notes,
      slotNumber: slotNumber ?? this.slotNumber,
      renewalStatus: renewalStatus ?? this.renewalStatus,
      renewalReminderSent: renewalReminderSent ?? this.renewalReminderSent,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
