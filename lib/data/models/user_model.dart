import 'package:json_annotation/json_annotation.dart';
import 'package:account_manager/domain/entities/user_entity.dart';

// part 'user_model.g.dart';

/// User model for data layer serialization/deserialization
@JsonSerializable()
class UserModel {
  /// Creates a user model
  const UserModel({
    required this.id,
    required this.email,
    this.name,
    this.avatarUrl,
    this.emailConfirmed = false,
    this.createdAt,
    this.lastSignInAt,
  });

  /// Creates a user model from JSON
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      name: json['name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      emailConfirmed: json['email_confirmed'] as bool? ?? false,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : null,
      lastSignInAt: json['last_sign_in_at'] != null ? DateTime.parse(json['last_sign_in_at'] as String) : null,
    );
  }

  /// Creates a user model from a user entity
  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      id: entity.id,
      email: entity.email,
      name: entity.name,
      avatarUrl: entity.avatarUrl,
      emailConfirmed: entity.emailConfirmed,
      createdAt: entity.createdAt,
      lastSignInAt: entity.lastSignInAt,
    );
  }

  /// Unique identifier for the user
  final String id;

  /// User's email address
  final String email;

  /// User's display name (optional)
  final String? name;

  /// URL to user's avatar image (optional)
  @JsonKey(name: 'avatar_url')
  final String? avatarUrl;

  /// Whether the user's email has been confirmed
  @JsonKey(name: 'email_confirmed')
  final bool emailConfirmed;

  /// When the user account was created
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  /// When the user last signed in
  @JsonKey(name: 'last_sign_in_at')
  final DateTime? lastSignInAt;

  /// Converts this model to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'avatar_url': avatarUrl,
      'email_confirmed': emailConfirmed,
      'created_at': createdAt?.toIso8601String(),
      'last_sign_in_at': lastSignInAt?.toIso8601String(),
    };
  }

  /// Converts this model to a domain entity
  UserEntity toEntity() {
    return UserEntity(
      id: id,
      email: email,
      name: name,
      avatarUrl: avatarUrl,
      emailConfirmed: emailConfirmed,
      createdAt: createdAt,
      lastSignInAt: lastSignInAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserModel &&
        other.id == id &&
        other.email == email &&
        other.name == name &&
        other.avatarUrl == avatarUrl &&
        other.emailConfirmed == emailConfirmed &&
        other.createdAt == createdAt &&
        other.lastSignInAt == lastSignInAt;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      email,
      name,
      avatarUrl,
      emailConfirmed,
      createdAt,
      lastSignInAt,
    );
  }

  @override
  String toString() {
    return 'UserModel(id: $id, email: $email, name: $name, '
        'emailConfirmed: $emailConfirmed)';
  }
}

