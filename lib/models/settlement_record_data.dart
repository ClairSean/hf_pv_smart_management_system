import 'package:hive/hive.dart';

// 删除结算周期类型枚举及其相关代码

part 'settlement_record_data.g.dart';

// 结算状态枚举 - 改为三个状态：待开票、已开票未收款、已开票已收款
enum SettlementStatus {
  @HiveField(0)
  pendingInvoice, // 待开票
  @HiveField(1)
  invoicedUnpaid, // 已开票未收款
  @HiveField(2)
  invoicedPaid, // 已开票已收款
}

// 为SettlementStatus枚举创建适配器
class SettlementStatusAdapter extends TypeAdapter<SettlementStatus> {
  @override
  final int typeId = 9; // 使用新的typeId

  @override
  SettlementStatus read(BinaryReader reader) {
    return SettlementStatus.values[reader.readByte()];
  }

  @override
  void write(BinaryWriter writer, SettlementStatus obj) {
    writer.writeByte(obj.index);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SettlementStatusAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// 注册SettlementStatus适配器
void registerSettlementStatusAdapter() {
  if (!Hive.isAdapterRegistered(9)) {
    Hive.registerAdapter(SettlementStatusAdapter());
  }
}

@HiveType(typeId: 8) // 使用新的typeId
class SettlementRecord extends HiveObject {
  // 关联的电站ID
  @HiveField(0)
  String stationId;

  // 删除结算周期类型字段

  // 开始年月
  @HiveField(1) // 更新HiveField索引，之前是2
  String startMonth;

  // 结束年月
  @HiveField(2) // 更新HiveField索引，之前是3
  String endMonth;

  // 总发电量（kWh）
  @HiveField(3) // 更新HiveField索引，之前是4
  double totalGeneration;

  // 客户用电量（kWh）
  @HiveField(4) // 更新HiveField索引，之前是5
  double customerUsage;

  // 上网电量（kWh）
  @HiveField(5) // 更新HiveField索引，之前是6
  double gridExport;

  // 调整后客户电价（元/度）
  @HiveField(8) // 更新HiveField索引，之前是9
  double customerPrice;

  // 调整后上网电价（元/度）
  @HiveField(9) // 更新HiveField索引，之前是10
  double gridPrice;

  // 客户电费（元）
  @HiveField(10) // 更新HiveField索引，之前是11
  double customerPayment;

  // 上网电费（元）
  @HiveField(11) // 更新HiveField索引，之前是12
  double gridPayment;

  // 总电费（元）
  @HiveField(12) // 更新HiveField索引，之前是13
  double totalPayment;

  // 客户电费结算状态 - 新增字段
  @HiveField(13) // 更新HiveField索引，之前是14
  SettlementStatus customerPaymentStatus;

  // 上网电费结算状态 - 新增字段
  @HiveField(14) // 更新HiveField索引，之前是15
  SettlementStatus gridPaymentStatus;

  // 备注
  @HiveField(15) // 更新HiveField索引，之前是16
  String? remark;

  // 创建时间
  @HiveField(16) // 更新HiveField索引，之前是17
  DateTime createdAt;

  // 创建人
  @HiveField(17) // 更新HiveField索引，之前是18
  String createdBy;

  // 是否已删除（软删除）
  @HiveField(18) // 新增HiveField索引
  bool isDeleted;

  // 修改时间 - 新增字段
  @HiveField(19)
  DateTime? lastModifiedAt;

  SettlementRecord({
    required this.stationId,
    required this.startMonth,
    required this.endMonth,
    required this.totalGeneration,
    required this.customerUsage,
    required this.gridExport,
    required this.customerPrice,
    required this.gridPrice,
    required this.customerPayment,
    required this.gridPayment,
    required this.totalPayment,
    this.customerPaymentStatus = SettlementStatus.pendingInvoice, // 默认为待开票
    this.gridPaymentStatus = SettlementStatus.pendingInvoice, // 默认为待开票
    this.remark,
    this.createdBy = '系统管理员',
    this.isDeleted = false,
  }) : createdAt = DateTime.now(),
       lastModifiedAt = DateTime.now();

  // 检查是否与其他结算记录存在冲突
  bool hasConflictWith(SettlementRecord other) {
    // 相同电站且时间范围有重叠
    return stationId == other.stationId &&
        ((startMonth.compareTo(other.startMonth) >= 0 &&
                startMonth.compareTo(other.endMonth) <= 0) ||
            (endMonth.compareTo(other.startMonth) >= 0 &&
                endMonth.compareTo(other.endMonth) <= 0) ||
            (startMonth.compareTo(other.startMonth) <= 0 &&
                endMonth.compareTo(other.endMonth) >= 0));
  }
}
