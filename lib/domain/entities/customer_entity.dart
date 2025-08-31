import 'package:account_manager/core/constants/enums.dart';
import 'package:hive/hive.dart';

// part 'customer_entity.g.dart';

/// Customer entity representing a customer in a shared account
@HiveType(typeId: 6)
class CustomerEntity extends HiveObject {
  /// Creates a new customer entity
  CustomerEntity({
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

  /// Unique identifier for the customer
  @HiveField(0)
  final String id;

  /// ID of the associated account
  @HiveField(1)
  final String accountId;

  /// Customer's name
  @HiveField(2)
  final String customerName;

  /// Customer's email address (optional)
  @HiveField(3)
  final String? customerEmail;

  /// Customer's phone number (optional)
  @HiveField(4)
  final String? customerPhone;

  /// When the customer purchased the subscription
  @HiveField(5)
  final DateTime purchaseDate;

  /// Duration of subscription in days
  @HiveField(6)
  final int durationDays;

  /// When the customer's subscription expires
  @HiveField(7)
  final DateTime expiryDate;

  /// Amount paid by the customer
  @HiveField(8)
  final double amountPaid;

  /// Payment status
  @HiveField(9)
  final PaymentStatus paymentStatus;

  /// Additional notes about the customer
  @HiveField(10)
  final String? notes;

  /// Slot number in the shared account (1-8)
  @HiveField(11)
  final int slotNumber;

  /// Renewal status
  @HiveField(12)
  final RenewalStatus renewalStatus;

  /// Whether renewal reminder has been sent
  @HiveField(13)
  final bool renewalReminderSent;

  /// When the customer record was created
  @HiveField(14)
  final DateTime? createdAt;

  /// When the customer record was last updated
  @HiveField(15)
  final DateTime? updatedAt;

  /// Calculate days remaining until expiry
  int get daysRemaining {
    final now = DateTime.now();
    final difference = expiryDate.difference(now);
    return difference.inDays.clamp(0, double.infinity).toInt();
  }

  /// Check if customer subscription is expired
  bool get isExpired => DateTime.now().isAfter(expiryDate);

  /// Check if customer subscription is expiring soon (within 3 days)
  bool get isExpiringSoon => daysRemaining <= 3 && !isExpired;

  /// Get expiry priority for sorting/filtering
  ExpiryPriority get expiryPriority {
    if (isExpired) return ExpiryPriority.expired;
    if (isExpiringSoon) return ExpiryPriority.expiringSoon;
    return ExpiryPriority.active;
  }

  /// Check if payment is fully paid
  bool get isFullyPaid => paymentStatus == PaymentStatus.paid;

  /// Check if payment is due
  bool get isPaymentDue => paymentStatus == PaymentStatus.due;

  /// Check if payment is partial
  bool get isPartialPayment => paymentStatus == PaymentStatus.partial;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CustomerEntity &&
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
    return 'CustomerEntity(id: $id, name: $customerName, slot: $slotNumber, '
        'paymentStatus: $paymentStatus, expiryDate: $expiryDate)';
  }

  /// Creates a copy of this customer with updated fields
  CustomerEntity copyWith({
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
    return CustomerEntity(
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
