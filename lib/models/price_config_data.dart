import 'package:hive/hive.dart';

part 'price_config_data.g.dart';

// 电价类型枚举
enum PriceType {
  @HiveField(0)
  customer, // 客户电价（自用部分）
  @HiveField(1)
  grid, // 上网电价（售电给电网部分）
}

// 为PriceType枚举创建适配器
class PriceTypeAdapter extends TypeAdapter<PriceType> {
  @override
  final int typeId = 5; // 使用新的typeId，确保不与其他适配器冲突

  @override
  PriceType read(BinaryReader reader) {
    return PriceType.values[reader.readByte()];
  }

  @override
  void write(BinaryWriter writer, PriceType obj) {
    writer.writeByte(obj.index);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PriceTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// 注册PriceType适配器
void registerPriceTypeAdapter() {
  if (!Hive.isAdapterRegistered(5)) {
    Hive.registerAdapter(PriceTypeAdapter());
  }
}

@HiveType(typeId: 4) // 使用新的typeId
class ElectricityPriceConfig extends HiveObject {
  // 关联的电站ID
  @HiveField(0)
  String stationId;

  // 电价类型（客户电价/上网电价）
  @HiveField(1)
  PriceType priceType;

  // 生效开始年月（格式：yyyy-MM）
  @HiveField(2)
  String startMonth;

  // 生效结束年月（格式：yyyy-MM）
  @HiveField(3)
  String endMonth;

  // 单价（元/度，保留4位小数）
  @HiveField(4)
  double price;

  // 备注（可选）
  @HiveField(5)
  String? remark;

  // 创建时间
  @HiveField(6)
  DateTime createdAt;

  // 是否已删除（软删除）
  @HiveField(7)
  bool isDeleted;

  // 修改时间（可空）
  @HiveField(8)
  DateTime? lastModifiedAt;

  ElectricityPriceConfig({
    required this.stationId,
    required this.priceType,
    required this.startMonth,
    required this.endMonth,
    required this.price,
    this.remark,
    this.isDeleted = false,
  }) : createdAt = DateTime.now();

  // 检查价格格式是否正确（最多保留4位小数）
  bool isValidPrice() {
    // 使用正则表达式检查小数位数不超过4位
    final priceStr = price.toString();
    final parts = priceStr.split('.');
    if (parts.length > 1) {
      return parts[1].length <= 4;
    }
    return true;
  }

  // 检查时间区间是否合法
  bool isValidDateRange() {
    if (startMonth.isEmpty || endMonth.isEmpty) return false;

    // 简单验证格式（yyyy-MM）
    final startMatch = RegExp(r'^\d{4}-\d{2}$').hasMatch(startMonth);
    final endMatch = RegExp(r'^\d{4}-\d{2}$').hasMatch(endMonth);

    if (!startMatch || !endMatch) return false;

    // 验证开始时间不晚于结束时间
    final startParts = startMonth.split('-');
    final endParts = endMonth.split('-');

    final startYear = int.parse(startParts[0]);
    final startMonthNum = int.parse(startParts[1]);
    final endYear = int.parse(endParts[0]);
    final endMonthNum = int.parse(endParts[1]);

    if (startYear > endYear) return false;
    if (startYear == endYear && startMonthNum > endMonthNum) return false;

    return true;
  }

  // 检查与其他电价配置是否有冲突
  bool hasConflictWith(ElectricityPriceConfig other) {
    // 相同电站且相同电价类型
    if (stationId != other.stationId || priceType != other.priceType) {
      return false;
    }

    // 时间区间有重叠
    final startParts = startMonth.split('-');
    final endParts = endMonth.split('-');
    final otherStartParts = other.startMonth.split('-');
    final otherEndParts = other.endMonth.split('-');

    final startYear = int.parse(startParts[0]);
    final startMonthNum = int.parse(startParts[1]);
    final endYear = int.parse(endParts[0]);
    final endMonthNum = int.parse(endParts[1]);

    final otherStartYear = int.parse(otherStartParts[0]);
    final otherStartMonthNum = int.parse(otherStartParts[1]);
    final otherEndYear = int.parse(otherEndParts[0]);
    final otherEndMonthNum = int.parse(otherEndParts[1]);

    // 计算月份总数进行比较
    final startTotalMonths = startYear * 12 + startMonthNum;
    final endTotalMonths = endYear * 12 + endMonthNum;
    final otherStartTotalMonths = otherStartYear * 12 + otherStartMonthNum;
    final otherEndTotalMonths = otherEndYear * 12 + otherEndMonthNum;

    // 检查重叠条件
    return !(endTotalMonths < otherStartTotalMonths ||
        startTotalMonths > otherEndTotalMonths);
  }
}
