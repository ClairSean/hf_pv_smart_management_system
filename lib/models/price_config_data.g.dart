// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'price_config_data.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ElectricityPriceConfigAdapter
    extends TypeAdapter<ElectricityPriceConfig> {
  @override
  final int typeId = 4;

  @override
  ElectricityPriceConfig read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ElectricityPriceConfig(
      stationId: fields[0] as String,
      priceType: fields[1] as PriceType,
      startMonth: fields[2] as String,
      endMonth: fields[3] as String,
      price: fields[4] as double,
      remark: fields[5] as String?,
      isDeleted: fields[7] as bool,
    )
      ..createdAt = fields[6] as DateTime
      ..lastModifiedAt = fields[8] as DateTime?;
  }

  @override
  void write(BinaryWriter writer, ElectricityPriceConfig obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.stationId)
      ..writeByte(1)
      ..write(obj.priceType)
      ..writeByte(2)
      ..write(obj.startMonth)
      ..writeByte(3)
      ..write(obj.endMonth)
      ..writeByte(4)
      ..write(obj.price)
      ..writeByte(5)
      ..write(obj.remark)
      ..writeByte(6)
      ..write(obj.createdAt)
      ..writeByte(7)
      ..write(obj.isDeleted)
      ..writeByte(8)
      ..write(obj.lastModifiedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ElectricityPriceConfigAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
