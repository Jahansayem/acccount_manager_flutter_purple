import 'package:hive/hive.dart';

part 'user_entity.g.dart';

/// User entity representing the authenticated user in the domain layer
@HiveType(typeId: 3)
class UserEntity extends HiveObject {
  /// Creates a new user entity
  UserEntity({
    required this.id,
    required this.email,
    this.name,
    this.avatarUrl,
    this.emailConfirmed = false,
    this.createdAt,
    this.lastSignInAt,
  });

  /// Unique identifier for the user
  @HiveField(0)
  final String id;

  /// User's email address
  @HiveField(1)
  final String email;

  /// User's display name (optional)
  @HiveField(2)
  final String? name;

  /// URL to user's avatar image (optional)
  @HiveField(3)
  final String? avatarUrl;

  /// Whether the user's email has been confirmed
  @HiveField(4)
  final bool emailConfirmed;

  /// When the user account was created
  @HiveField(5)
  final DateTime? createdAt;

  /// When the user last signed in
  @HiveField(6)
  final DateTime? lastSignInAt;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserEntity &&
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
    return 'UserEntity(id: $id, email: $email, name: $name, '
        'emailConfirmed: $emailConfirmed)';
  }
}


