import 'package:hive/hive.dart';

part 'customer_note_entity.g.dart';

/// Customer note entity representing a note attached to a customer
@HiveType(typeId: 7)
class CustomerNoteEntity extends HiveObject {
  /// Creates a new customer note entity
  CustomerNoteEntity({
    required this.id,
    required this.customerId,
    required this.noteText,
    required this.createdAt,
    this.updatedAt,
  });

  /// Unique identifier for the customer note
  @HiveField(0)
  final String id;

  /// ID of the associated customer
  @HiveField(1)
  final String customerId;

  /// The note text content
  @HiveField(2)
  final String noteText;

  /// When the note was created
  @HiveField(3)
  final DateTime createdAt;

  /// When the note was last updated
  @HiveField(4)
  final DateTime? updatedAt;

  /// Converts this entity to JSON representation
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer_id': customerId,
      'note_text': noteText,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Creates a customer note entity from JSON
  factory CustomerNoteEntity.fromJson(Map<String, dynamic> json) {
    return CustomerNoteEntity(
      id: json['id'] as String,
      customerId: json['customer_id'] as String,
      noteText: json['note_text'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at'] as String) 
          : null,
    );
  }

  /// Returns a formatted time string (HH:mm format)
  String get formattedTime {
    return '${createdAt.hour.toString().padLeft(2, '0')}:${createdAt.minute.toString().padLeft(2, '0')}';
  }

  /// Returns a relative time string (e.g., "2h ago", "30m ago")
  String get relativeTime {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CustomerNoteEntity &&
        other.id == id &&
        other.customerId == customerId &&
        other.noteText == noteText &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return Object.hash(id, customerId, noteText, createdAt, updatedAt);
  }

  @override
  String toString() {
    return 'CustomerNoteEntity(id: $id, customerId: $customerId, '
        'noteText: ${noteText.length > 50 ? "${noteText.substring(0, 50)}..." : noteText}, '
        'createdAt: $createdAt)';
  }

  /// Creates a copy of this entity with updated fields
  CustomerNoteEntity copyWith({
    String? id,
    String? customerId,
    String? noteText,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CustomerNoteEntity(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      noteText: noteText ?? this.noteText,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}