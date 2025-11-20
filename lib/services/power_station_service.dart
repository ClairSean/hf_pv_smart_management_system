import 'package:hive/hive.dart';
import '../models/power_station_data.dart';
import '../utils/import_export_utils.dart';

class PowerStationService {
  late Box<PowerStation> _powerStationBox;

  // 初始化Hive盒子
  Future<void> initHive() async {
    _powerStationBox = await Hive.openBox<PowerStation>('powerStationBox');
  }

  // 加载所有未删除的电站信息数据
  List<PowerStation> loadPowerStationData() {
    return _powerStationBox.values
        .where((station) => station.isDeleted != true)
        .toList();
  }

  // 加载所有已删除的电站信息
  List<PowerStation> loadDeletedPowerStations() {
    return _powerStationBox.values
        .where((station) => station.isDeleted == true)
        .toList();
  }

  // 保存新建电站信息
  void saveNewStation(PowerStation station) {
    _powerStationBox.add(station);
  }

  // 更新电站信息
  void updateStation(PowerStation station) {
    station.lastModifiedAt = DateTime.now();
    station.save();
  }

  // 删除电站（软删除）
  void deleteStation(PowerStation station) {
    station.isDeleted = true;
    station.lastModifiedAt = DateTime.now();
    station.save();
  }

  // 恢复电站
  void restoreStation(PowerStation station) {
    station.isDeleted = false;
    station.lastModifiedAt = DateTime.now();
    station.save();
  }

  // 导出电站数据（只支持Excel格式）
  Future<String> exportStations(String filePath) async {
    final stations = loadPowerStationData();
    return await ImportExportUtils.exportToExcel(stations, filePath);
  }

  // 导入电站数据（只支持Excel格式）
  Future<int> importStations(dynamic file) async {
    List<Map<String, dynamic>> data = await ImportExportUtils.importFromExcel(
      file,
    );

    int importedCount = 0;
    final now = DateTime.now();

    for (var item in data) {
      // 检查是否已存在相同ID的电站
      final existingStation = _powerStationBox.values.firstWhere(
        (s) => s.id == item['id'],
        orElse: () => PowerStation(
          id: '',
          name: '',
          capacity: 0,
          installationDate: now,
          gridConnectionDate: now,
          inverterCount: 0,
          componentType: '',
          componentCount: 0,
          expectedAnnualOutput: 0,
          address: '',
          contactPerson: '',
          contactNumber: '',
          isDeleted: false,
        ),
      );

      if (existingStation.id.isEmpty) {
        // 创建新电站
        final newStation = PowerStation(
          id: item['id'],
          name: item['name'],
          capacity: item['capacity'],
          installationDate: item['installationDate'],
          gridConnectionDate: item['gridConnectionDate'],
          inverterCount: item['inverterCount'],
          componentType: item['componentType'],
          componentCount: item['componentCount'],
          expectedAnnualOutput: item['expectedAnnualOutput'],
          address: item['address'],
          contactPerson: item['contactPerson'],
          contactNumber: item['contactNumber'],
          isDeleted: false,
        );
        saveNewStation(newStation);
      } else {
        // 更新现有电站
        existingStation.name = item['name'];
        existingStation.capacity = item['capacity'];
        existingStation.installationDate = item['installationDate'];
        existingStation.gridConnectionDate = item['gridConnectionDate'];
        existingStation.inverterCount = item['inverterCount'];
        existingStation.componentType = item['componentType'];
        existingStation.componentCount = item['componentCount'];
        existingStation.expectedAnnualOutput = item['expectedAnnualOutput'];
        existingStation.address = item['address'];
        existingStation.contactPerson = item['contactPerson'];
        existingStation.contactNumber = item['contactNumber'];
        existingStation.lastModifiedAt = now;
        existingStation.isDeleted = false;
        updateStation(existingStation);
      }
      importedCount++;
    }

    return importedCount;
  }

  // 下载模板（只支持Excel格式）
  Future<void> downloadTemplate(String savePath) async {
    await ImportExportUtils.downloadTemplate(savePath);
  }
}
