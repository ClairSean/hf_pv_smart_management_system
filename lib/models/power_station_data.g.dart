// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'power_station_data.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PowerStationAdapter extends TypeAdapter<PowerStation> {
  @override
  final int typeId = 3;

  @override
  PowerStation read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PowerStation(
      id: fields[0] as String,
      name: fields[1] as String,
      capacity: fields[2] as double,
      installationDate: fields[3] as DateTime,
      gridConnectionDate: fields[4] as DateTime,
      inverterCount: fields[5] as int,
      componentType: fields[6] as String,
      componentCount: fields[7] as int,
      expectedAnnualOutput: fields[8] as double,
      address: fields[9] as String,
      contactPerson: fields[10] as String,
      contactNumber: fields[11] as String,
      isDeleted: fields[14] as bool,
    )
      ..createdAt = fields[12] as DateTime
      ..lastModifiedAt = fields[13] as DateTime;
  }

  @override
  void write(BinaryWriter writer, PowerStation obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.capacity)
      ..writeByte(3)
      ..write(obj.installationDate)
      ..writeByte(4)
      ..write(obj.gridConnectionDate)
      ..writeByte(5)
      ..write(obj.inverterCount)
      ..writeByte(6)
      ..write(obj.componentType)
      ..writeByte(7)
      ..write(obj.componentCount)
      ..writeByte(8)
      ..write(obj.expectedAnnualOutput)
      ..writeByte(9)
      ..write(obj.address)
      ..writeByte(10)
      ..write(obj.contactPerson)
      ..writeByte(11)
      ..write(obj.contactNumber)
      ..writeByte(12)
      ..write(obj.createdAt)
      ..writeByte(13)
      ..write(obj.lastModifiedAt)
      ..writeByte(14)
      ..write(obj.isDeleted);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PowerStationAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
