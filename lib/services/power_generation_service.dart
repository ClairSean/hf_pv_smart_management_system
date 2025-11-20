import 'dart:io';
import 'package:hive/hive.dart';
import 'package:hf_pv_smart_management_system/models/power_generation_data.dart';
import 'package:hf_pv_smart_management_system/utils/import_export_utils.dart';

class PowerGenerationService {
  late Box<PowerGenerationData> _generationDataBox;

  // 初始化Hive数据库
  Future<void> initHive() async {
    _generationDataBox = await Hive.openBox<PowerGenerationData>(
      'powerGenerationDataBox',
    );
  }

  // 加载发电数据
  List<PowerGenerationData> loadGenerationData(String stationId) {
    return _generationDataBox.values
        .where((data) => data.stationId == stationId && !data.isDeleted)
        .toList()
      ..sort((a, b) => b.yearMonth.compareTo(a.yearMonth));
  }

  // 根据选择的年份筛选数据
  List<PowerGenerationData> filterDataByYear(
    List<PowerGenerationData> generationDataList,
    String year,
    String stationId,
  ) {
    return generationDataList
        .where(
          (data) =>
              data.yearMonth.startsWith(year) && data.stationId == stationId,
        )
        .toList()
      ..sort((a, b) => a.yearMonth.compareTo(b.yearMonth));
  }

  // 提取所有可用年份
  List<String> extractAvailableYears(
    List<PowerGenerationData> generationDataList,
  ) {
    return generationDataList
        .map((data) => data.yearMonth.substring(0, 4))
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));
  }

  // 保存发电数据
  Future<void> saveGenerationData(PowerGenerationData newData) async {
    await _generationDataBox.add(newData);
  }

  // 检查是否存在冲突
  bool hasConflict(
    PowerGenerationData newData,
    List<PowerGenerationData> generationDataList,
  ) {
    for (var existingData in generationDataList) {
      if (existingData.hasConflictWith(newData)) {
        return true;
      }
    }
    return false;
  }

  // 检查编辑时是否存在冲突（排除自身）
  bool checkEditConflict(
    PowerGenerationData editedData,
    List<PowerGenerationData> generationDataList,
    dynamic currentKey,
  ) {
    for (var existingData in generationDataList) {
      if (existingData.key == currentKey) {
        continue;
      }
      if (existingData.hasConflictWith(editedData)) {
        return true;
      }
    }
    return false;
  }

  // 删除发电数据（软删除）
  Future<void> deleteGenerationData(dynamic id) async {
    final data = _generationDataBox.values.firstWhere((d) => d.key == id);
    data.isDeleted = true;
    await data.save();
  }

  // 获取最大值用于图表Y轴范围
  double getMaxValue(List<PowerGenerationData> dataList) {
    double maxValue = 0;
    for (var data in dataList) {
      maxValue = [
        maxValue,
        data.totalGeneration,
        data.gridExport,
        data.customerUsage,
      ].reduce((a, b) => a > b ? a : b);
    }
    return maxValue;
  }

  // 导出全部发电数据
  Future<String> exportAllGenerationData(String filePath) async {
    final allData =
        _generationDataBox.values.where((data) => !data.isDeleted).toList()
          ..sort((a, b) => b.yearMonth.compareTo(a.yearMonth));

    return await ImportExportUtils.exportGenerationDataToExcel(
      allData,
      filePath,
    );
  }

  // 导出指定电站的发电数据
  Future<String> exportStationGenerationData(
    String stationId,
    String filePath,
  ) async {
    final stationData =
        _generationDataBox.values
            .where((data) => data.stationId == stationId && !data.isDeleted)
            .toList()
          ..sort((a, b) => b.yearMonth.compareTo(a.yearMonth));

    return await ImportExportUtils.exportGenerationDataToExcel(
      stationData,
      filePath,
    );
  }

  // 导入发电数据
  Future<int> importGenerationData(File file) async {
    int importedCount = 0;

    try {
      final dataList = await ImportExportUtils.importGenerationDataFromExcel(
        file,
      );

      // 获取所有未删除的数据用于冲突检查
      final existingData = _generationDataBox.values
          .where((data) => !data.isDeleted)
          .toList();

      for (var data in dataList) {
        final newData = PowerGenerationData(
          stationId: data['stationId'],
          yearMonth: data['yearMonth'],
          totalGeneration: data['totalGeneration'],
          gridExport: data['gridExport'],
          customerUsage: data['customerUsage'],
          remark: data['remark'],
        );

        // 验证数据
        if (!newData.isValidYearMonth() || !newData.isValidData()) {
          continue; // 跳过无效数据
        }

        // 检查冲突
        bool hasConflict = false;
        for (var existing in existingData) {
          if (newData.hasConflictWith(existing)) {
            hasConflict = true;
            break;
          }
        }

        if (!hasConflict) {
          await _generationDataBox.add(newData);
          existingData.add(newData); // 添加到现有数据中，避免同一文件内的冲突
          importedCount++;
        }
      }
    } catch (e) {
      rethrow;
    }

    return importedCount;
  }

  // 下载发电数据模板
  Future<void> downloadTemplate(String savePath) async {
    await ImportExportUtils.downloadGenerationDataTemplate(savePath);
  }
}
