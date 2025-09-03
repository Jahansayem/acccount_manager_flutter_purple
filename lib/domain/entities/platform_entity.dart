import 'package:account_manager/core/constants/enums.dart';
import 'package:hive/hive.dart';

part 'platform_entity.g.dart';

/// Platform entity representing a service platform in the domain layer
@HiveType(typeId: 4)
class PlatformEntity extends HiveObject {
  /// Creates a new platform entity
  PlatformEntity({
    required this.id,
    required this.name,
    this.description,
    required this.iconType,
    this.iconValue,
    this.colorHex = '#000000',
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  /// Unique identifier for the platform
  @HiveField(0)
  final String id;

  /// Platform name (e.g., Netflix, Spotify)
  @HiveField(1)
  final String name;

  /// Optional description of the platform
  @HiveField(2)
  final String? description;

  /// Type of icon (emoji, image, text, url)
  @HiveField(3)
  final IconType iconType;

  /// Icon value based on type (emoji character, image URL, text, or favicon URL)
  @HiveField(4)
  final String? iconValue;

  /// Hex color code for the platform theme
  @HiveField(5)
  final String colorHex;

  /// Whether the platform is active/available
  @HiveField(6)
  final bool isActive;

  /// When the platform was created
  @HiveField(7)
  final DateTime? createdAt;

  /// When the platform was last updated
  @HiveField(8)
  final DateTime? updatedAt;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PlatformEntity &&
        other.id == id &&
        other.name == name &&
        other.description == description &&
        other.iconType == iconType &&
        other.iconValue == iconValue &&
        other.colorHex == colorHex &&
        other.isActive == isActive &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      name,
      description,
      iconType,
      iconValue,
      colorHex,
      isActive,
      createdAt,
      updatedAt,
    );
  }

  @override
  String toString() {
    return 'PlatformEntity(id: $id, name: $name, iconType: $iconType, '
        'isActive: $isActive)';
  }

  /// Creates a copy of this platform with updated fields
  PlatformEntity copyWith({
    String? id,
    String? name,
    String? description,
    IconType? iconType,
    String? iconValue,
    String? colorHex,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PlatformEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      iconType: iconType ?? this.iconType,
      iconValue: iconValue ?? this.iconValue,
      colorHex: colorHex ?? this.colorHex,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Convert to JSON for serialization
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'iconType': iconType.name,
      'iconValue': iconValue,
      'colorHex': colorHex,
      'isActive': isActive,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  /// Create from JSON for deserialization
  factory PlatformEntity.fromJson(Map<String, dynamic> json) {
    return PlatformEntity(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      iconType: IconType.values.firstWhere((e) => e.name == json['iconType']),
      iconValue: json['iconValue'] as String?,
      colorHex: json['colorHex'] as String? ?? '#000000',
      isActive: json['isActive'] as bool? ?? true,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt'] as String) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt'] as String) : null,
    );
  }
}
