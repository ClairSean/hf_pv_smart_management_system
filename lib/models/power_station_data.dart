import 'package:hive/hive.dart';

part 'power_station_data.g.dart';

@HiveType(typeId: 3)
class PowerStation extends HiveObject {
  // 唯一电站编号
  @HiveField(0)
  String id;

  // 电站名称
  @HiveField(1)
  String name;

  // 电站装机容量
  @HiveField(2)
  double capacity;

  // 电站安装日期
  @HiveField(3)
  DateTime installationDate;

  // 电站并网日期
  @HiveField(4)
  DateTime gridConnectionDate;

  // 逆变器数量
  @HiveField(5)
  int inverterCount;

  // 电站组件型号
  @HiveField(6)
  String componentType;

  // 电站组件数量
  @HiveField(7)
  int componentCount;

  // 电站预期年发电量
  @HiveField(8)
  double expectedAnnualOutput;

  // 电站地址
  @HiveField(9)
  String address;

  // 电站负责人
  @HiveField(10)
  String contactPerson;

  // 电站负责人联系方式
  @HiveField(11)
  String contactNumber;

  // 创建时间
  @HiveField(12)
  DateTime createdAt;

  // 最后修改时间
  @HiveField(13)
  DateTime lastModifiedAt;

  // 标记是否已删除
  @HiveField(14)
  bool isDeleted;

  PowerStation({
    required this.id,
    required this.name,
    required this.capacity,
    required this.installationDate,
    required this.gridConnectionDate,
    required this.inverterCount,
    required this.componentType,
    required this.componentCount,
    required this.expectedAnnualOutput,
    required this.address,
    required this.contactPerson,
    required this.contactNumber,
    this.isDeleted = false,
  }) : createdAt = DateTime.now(),
       lastModifiedAt = DateTime.now();
}
