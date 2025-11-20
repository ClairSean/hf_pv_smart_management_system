// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'power_generation_data.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PowerGenerationDataAdapter extends TypeAdapter<PowerGenerationData> {
  @override
  final int typeId = 6;

  @override
  PowerGenerationData read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PowerGenerationData(
      stationId: fields[0] as String,
      yearMonth: fields[1] as String,
      totalGeneration: fields[2] as double,
      gridExport: fields[3] as double,
      customerUsage: fields[4] as double?,
      isDeleted: fields[6] as bool,
      remark: fields[7] as String?,
    )
      ..createdAt = fields[5] as DateTime
      ..lastModifiedAt = fields[8] as DateTime?;
  }

  @override
  void write(BinaryWriter writer, PowerGenerationData obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.stationId)
      ..writeByte(1)
      ..write(obj.yearMonth)
      ..writeByte(2)
      ..write(obj.totalGeneration)
      ..writeByte(3)
      ..write(obj.gridExport)
      ..writeByte(4)
      ..write(obj.customerUsage)
      ..writeByte(5)
      ..write(obj.createdAt)
      ..writeByte(6)
      ..write(obj.isDeleted)
      ..writeByte(7)
      ..write(obj.remark)
      ..writeByte(8)
      ..write(obj.lastModifiedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PowerGenerationDataAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
