import 'package:hive/hive.dart';
import 'package:hf_pv_smart_management_system/models/price_config_data.dart';
import 'dart:io';
import 'package:hf_pv_smart_management_system/utils/import_export_utils.dart';

class ElectricityPriceService {
  late Box<ElectricityPriceConfig> _priceConfigBox;

  Future<void> init() async {
    // 确保已注册适配器
    registerPriceTypeAdapter();

    _priceConfigBox = await Hive.openBox<ElectricityPriceConfig>(
      'electricityPriceConfigBox',
    );
  }

  // 获取指定电站的所有未删除的电价配置
  List<ElectricityPriceConfig> getPriceConfigs(String stationId) {
    return _priceConfigBox.values
        .where((config) => config.stationId == stationId && !config.isDeleted)
        .toList()
      ..sort((a, b) {
        if (a.priceType != b.priceType) {
          return a.priceType.index.compareTo(b.priceType.index);
        }
        return a.startMonth.compareTo(b.startMonth);
      });
  }

  // 添加新的电价配置
  Future<void> addPriceConfig(ElectricityPriceConfig config) async {
    config.lastModifiedAt = DateTime.now();
    await _priceConfigBox.add(config);
  }

  // 更新电价配置
  Future<void> updatePriceConfig(ElectricityPriceConfig config) async {
    config.lastModifiedAt = DateTime.now();
    await config.save();
  }

  // 软删除电价配置
  Future<void> deletePriceConfig(dynamic id) async {
    final config = _priceConfigBox.values.firstWhere((c) => c.key == id);
    config.isDeleted = true;
    await config.save();
  }

  // 检查新配置是否与现有配置存在冲突
  bool hasConflict(
    ElectricityPriceConfig newConfig,
    List<ElectricityPriceConfig> existingConfigs,
    dynamic excludeId,
  ) {
    // 遍历所有现有未删除的配置
    for (var existingConfig in existingConfigs) {
      // 如果提供了excludeId，则排除该配置（用于编辑时）
      if (excludeId != null && existingConfig.key == excludeId) {
        continue;
      }
      // 检查是否为同一电价类型且存在时间冲突
      if (existingConfig.priceType == newConfig.priceType &&
          existingConfig.hasConflictWith(newConfig)) {
        return true;
      }
    }
    return false;
  }

  // 导出电价配置
  Future<String> exportPriceConfigs(String savePath) async {
    // 获取所有未删除的电价配置
    List<ElectricityPriceConfig> configs = _priceConfigBox.values
        .where((config) => !config.isDeleted)
        .toList();

    return await ImportExportUtils.exportPriceConfigsToExcel(configs, savePath);
  }

  // 导出全部电价配置
  Future<String> exportAllPriceConfigs(String savePath) async {
    // 获取所有未删除的电价配置
    List<ElectricityPriceConfig> configs = _priceConfigBox.values
        .where((config) => !config.isDeleted)
        .toList();

    return await ImportExportUtils.exportPriceConfigsToExcel(configs, savePath);
  }

  // 导出指定电站的电价配置
  Future<String> exportStationPriceConfigs(
    String stationId,
    String savePath,
  ) async {
    // 获取指定电站的所有未删除的电价配置
    List<ElectricityPriceConfig> configs = _priceConfigBox.values
        .where((config) => config.stationId == stationId && !config.isDeleted)
        .toList();

    return await ImportExportUtils.exportPriceConfigsToExcel(configs, savePath);
  }

  // 导入电价配置
  Future<int> importPriceConfigs(File file) async {
    List<Map<String, dynamic>> data =
        await ImportExportUtils.importPriceConfigsFromExcel(file);
    int importedCount = 0;

    for (var item in data) {
      try {
        ElectricityPriceConfig config = ElectricityPriceConfig(
          stationId: item['stationId'],
          priceType: item['priceType'],
          startMonth: item['startMonth'],
          endMonth: item['endMonth'],
          price: item['price'],
          remark: item['remark'],
        );

        // 验证数据
        if (config.isValidPrice() && config.isValidDateRange()) {
          // 修改：只检查未删除的数据是否存在冲突
          if (!hasConflict(
            config,
            _priceConfigBox.values.where((c) => !c.isDeleted).toList(),
            null,
          )) {
            await addPriceConfig(config);
            importedCount++;
          }
        }
      } catch (e) {
        // 跳过无效数据
        continue;
      }
    }

    return importedCount;
  }

  // 下载电价配置模板
  Future<void> downloadTemplate(String savePath) async {
    await ImportExportUtils.downloadPriceConfigTemplate(savePath);
  }
}
