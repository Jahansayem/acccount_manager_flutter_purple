import 'package:json_annotation/json_annotation.dart';
import 'package:account_manager/domain/entities/customer_note_entity.dart';

// part 'customer_note_model.g.dart';

/// Customer note model for data layer serialization/deserialization
@JsonSerializable()
class CustomerNoteModel {
  /// Creates a customer note model
  const CustomerNoteModel({
    required this.id,
    required this.customerId,
    required this.noteText,
    required this.createdAt,
    this.updatedAt,
  });

  /// Creates a customer note model from JSON
  factory CustomerNoteModel.fromJson(Map<String, dynamic> json) {
    return CustomerNoteModel(
      id: json['id'] as String,
      customerId: json['customer_id'] as String,
      noteText: json['note_text'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at'] as String) 
          : null,
      // Note: user_id field is ignored as it's not part of the domain model
      // It's handled at the database layer for RLS purposes
    );
  }

  /// Creates a customer note model from an entity
  factory CustomerNoteModel.fromEntity(CustomerNoteEntity entity) {
    return CustomerNoteModel(
      id: entity.id,
      customerId: entity.customerId,
      noteText: entity.noteText,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  /// Unique identifier for the customer note
  final String id;

  /// ID of the associated customer
  @JsonKey(name: 'customer_id')
  final String customerId;

  /// The note text content
  @JsonKey(name: 'note_text')
  final String noteText;

  /// When the note was created
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  /// When the note was last updated
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  /// Converts this model to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer_id': customerId,
      'note_text': noteText,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Converts this model to a domain entity
  CustomerNoteEntity toEntity() {
    return CustomerNoteEntity(
      id: id,
      customerId: customerId,
      noteText: noteText,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CustomerNoteModel &&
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
    return 'CustomerNoteModel(id: $id, customerId: $customerId, '
        'noteText: ${noteText.length > 50 ? "${noteText.substring(0, 50)}..." : noteText})';
  }

  /// Creates a copy of this model with updated fields
  CustomerNoteModel copyWith({
    String? id,
    String? customerId,
    String? noteText,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CustomerNoteModel(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      noteText: noteText ?? this.noteText,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}