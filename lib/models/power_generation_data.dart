import 'package:hive/hive.dart';

part 'power_generation_data.g.dart';

@HiveType(typeId: 6) // 使用新的typeId，确保不与其他适配器冲突
class PowerGenerationData extends HiveObject {
  // 关联的电站ID
  @HiveField(0)
  String stationId;

  // 年月（格式：yyyy-MM）
  @HiveField(1)
  String yearMonth;

  // 总发电量（kWh）
  @HiveField(2)
  double totalGeneration;

  // 上网电量（kWh）
  @HiveField(3)
  double gridExport;

  // 客户用电量（kWh）
  @HiveField(4)
  double customerUsage;

  // 创建时间
  @HiveField(5)
  DateTime createdAt;

  // 是否已删除（软删除）
  @HiveField(6)
  bool isDeleted;

  // 备注信息
  @HiveField(7)
  String? remark;

  // 添加修改时间字段
  @HiveField(8)
  DateTime? lastModifiedAt;

  PowerGenerationData({
    required this.stationId,
    required this.yearMonth,
    required this.totalGeneration,
    required this.gridExport,
    double? customerUsage, // 改为普通参数，不再使用this.前缀
    this.isDeleted = false,
    this.remark,
  }) : // 自动计算客户用电量（如果没有手动设置）
       customerUsage = (customerUsage ?? 0.0) > 0.0
           ? customerUsage!
           : (totalGeneration - gridExport),
       createdAt = DateTime.now() {
    // 新建数据时，设置修改时间为当前时间
    lastModifiedAt = DateTime.now();
  }

  // 检查年月格式是否正确（yyyy-MM）
  bool isValidYearMonth() {
    if (yearMonth.isEmpty) return false;
    final match = RegExp(r'^\d{4}-\d{2}$').hasMatch(yearMonth);
    return match;
  }

  // 检查电量数据是否合理
  bool isValidData() {
    // 总发电量和上网电量不能为负数
    if (totalGeneration < 0 || gridExport < 0 || customerUsage < 0) {
      return false;
    }
    return true;
  }

  // 更新数据，现在允许手动设置客户用电量
  void updateData({
    String? yearMonth,
    double? totalGeneration,
    double? gridExport,
    double? customerUsage,
    String? remark,
  }) {
    this.yearMonth = yearMonth ?? this.yearMonth;
    this.totalGeneration = totalGeneration ?? this.totalGeneration;
    this.gridExport = gridExport ?? this.gridExport;
    this.customerUsage =
        customerUsage ?? (this.totalGeneration - this.gridExport);
    this.remark = remark ?? this.remark;
    // 更新数据时，设置修改时间为当前时间
    lastModifiedAt = DateTime.now();
  }

  // 检查是否与其他发电数据存在年月冲突
  bool hasConflictWith(PowerGenerationData other) {
    // 相同电站且相同年月
    return stationId == other.stationId && yearMonth == other.yearMonth;
  }
}
