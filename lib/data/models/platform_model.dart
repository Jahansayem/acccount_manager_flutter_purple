import 'package:account_manager/domain/entities/platform_entity.dart';
import 'package:account_manager/core/constants/enums.dart';

/// Data model for platform that maps between entity and database
class PlatformModel {
  final String id;
  final String name;
  final String? description;
  final String iconType;
  final String? iconData;
  final String colorHex;
  final bool isActive;
  final String userId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  PlatformModel({
    required this.id,
    required this.name,
    this.description,
    required this.iconType,
    this.iconData,
    required this.colorHex,
    required this.isActive,
    required this.userId,
    this.createdAt,
    this.updatedAt,
  });

  /// Create model from JSON (database response)
  factory PlatformModel.fromJson(Map<String, dynamic> json) {
    return PlatformModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      iconType: json['icon_type'] as String,
      iconData: json['icon_data'] as String?,
      colorHex: json['color_hex'] as String? ?? '#000000',
      isActive: json['is_active'] as bool? ?? true,
      userId: json['user_id'] as String,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  /// Convert model to JSON (for database insert/update)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon_type': iconType,
      'icon_data': iconData,
      'color_hex': colorHex,
      'is_active': isActive,
      'user_id': userId,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Create model from entity
  factory PlatformModel.fromEntity(PlatformEntity entity, String userId) {
    return PlatformModel(
      id: entity.id,
      name: entity.name,
      description: entity.description,
      iconType: entity.iconType.name,
      iconData: entity.iconValue,
      colorHex: entity.colorHex,
      isActive: entity.isActive,
      userId: userId,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  /// Convert model to entity
  PlatformEntity toEntity() {
    return PlatformEntity(
      id: id,
      name: name,
      description: description,
      iconType: _parseIconType(iconType),
      iconValue: iconData,
      colorHex: colorHex,
      isActive: isActive,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  /// Parse icon type from string to enum
  IconType _parseIconType(String iconTypeString) {
    switch (iconTypeString.toLowerCase()) {
      case 'emoji':
        return IconType.emoji;
      case 'image':
        return IconType.image;
      case 'text':
        return IconType.text;
      case 'url':
        return IconType.url;
      default:
        return IconType.emoji;
    }
  }

  @override
  String toString() {
    return 'PlatformModel(id: $id, name: $name, iconType: $iconType, '
        'userId: $userId, isActive: $isActive)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PlatformModel &&
        other.id == id &&
        other.name == name &&
        other.description == description &&
        other.iconType == iconType &&
        other.iconData == iconData &&
        other.colorHex == colorHex &&
        other.isActive == isActive &&
        other.userId == userId;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      name,
      description,
      iconType,
      iconData,
      colorHex,
      isActive,
      userId,
    );
  }
}