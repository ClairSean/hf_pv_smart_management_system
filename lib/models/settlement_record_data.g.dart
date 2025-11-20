// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settlement_record_data.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SettlementRecordAdapter extends TypeAdapter<SettlementRecord> {
  @override
  final int typeId = 8;

  @override
  SettlementRecord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SettlementRecord(
      stationId: fields[0] as String,
      startMonth: fields[1] as String,
      endMonth: fields[2] as String,
      totalGeneration: fields[3] as double,
      customerUsage: fields[4] as double,
      gridExport: fields[5] as double,
      customerPrice: fields[8] as double,
      gridPrice: fields[9] as double,
      customerPayment: fields[10] as double,
      gridPayment: fields[11] as double,
      totalPayment: fields[12] as double,
      customerPaymentStatus: fields[13] as SettlementStatus,
      gridPaymentStatus: fields[14] as SettlementStatus,
      remark: fields[15] as String?,
      createdBy: fields[17] as String,
      isDeleted: fields[18] as bool,
    )
      ..createdAt = fields[16] as DateTime
      ..lastModifiedAt = fields[19] as DateTime?;
  }

  @override
  void write(BinaryWriter writer, SettlementRecord obj) {
    writer
      ..writeByte(18)
      ..writeByte(0)
      ..write(obj.stationId)
      ..writeByte(1)
      ..write(obj.startMonth)
      ..writeByte(2)
      ..write(obj.endMonth)
      ..writeByte(3)
      ..write(obj.totalGeneration)
      ..writeByte(4)
      ..write(obj.customerUsage)
      ..writeByte(5)
      ..write(obj.gridExport)
      ..writeByte(8)
      ..write(obj.customerPrice)
      ..writeByte(9)
      ..write(obj.gridPrice)
      ..writeByte(10)
      ..write(obj.customerPayment)
      ..writeByte(11)
      ..write(obj.gridPayment)
      ..writeByte(12)
      ..write(obj.totalPayment)
      ..writeByte(13)
      ..write(obj.customerPaymentStatus)
      ..writeByte(14)
      ..write(obj.gridPaymentStatus)
      ..writeByte(15)
      ..write(obj.remark)
      ..writeByte(16)
      ..write(obj.createdAt)
      ..writeByte(17)
      ..write(obj.createdBy)
      ..writeByte(18)
      ..write(obj.isDeleted)
      ..writeByte(19)
      ..write(obj.lastModifiedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SettlementRecordAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
