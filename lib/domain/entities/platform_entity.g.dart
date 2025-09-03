// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'platform_entity.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PlatformEntityAdapter extends TypeAdapter<PlatformEntity> {
  @override
  final int typeId = 4;

  @override
  PlatformEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PlatformEntity(
      id: fields[0] as String,
      name: fields[1] as String,
      description: fields[2] as String?,
      iconType: fields[3] as IconType,
      iconValue: fields[4] as String?,
      colorHex: fields[5] as String,
      isActive: fields[6] as bool,
      createdAt: fields[7] as DateTime?,
      updatedAt: fields[8] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, PlatformEntity obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.iconType)
      ..writeByte(4)
      ..write(obj.iconValue)
      ..writeByte(5)
      ..write(obj.colorHex)
      ..writeByte(6)
      ..write(obj.isActive)
      ..writeByte(7)
      ..write(obj.createdAt)
      ..writeByte(8)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlatformEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
