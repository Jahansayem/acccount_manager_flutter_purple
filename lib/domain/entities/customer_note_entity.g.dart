// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_note_entity.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CustomerNoteEntityAdapter extends TypeAdapter<CustomerNoteEntity> {
  @override
  final int typeId = 7;

  @override
  CustomerNoteEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CustomerNoteEntity(
      id: fields[0] as String,
      customerId: fields[1] as String,
      noteText: fields[2] as String,
      createdAt: fields[3] as DateTime,
      updatedAt: fields[4] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, CustomerNoteEntity obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.customerId)
      ..writeByte(2)
      ..write(obj.noteText)
      ..writeByte(3)
      ..write(obj.createdAt)
      ..writeByte(4)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CustomerNoteEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
