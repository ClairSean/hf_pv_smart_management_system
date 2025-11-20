import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:hf_pv_smart_management_system/models/settlement_record_data.dart';
import 'package:hf_pv_smart_management_system/models/power_generation_data.dart';
import 'package:hf_pv_smart_management_system/models/price_config_data.dart';
import 'package:hf_pv_smart_management_system/utils/import_export_utils.dart';

class SettlementRecordService {
  // Hive盒子引用
  late Box<SettlementRecord> _settlementRecordBox;
  late Box<PowerGenerationData> _generationDataBox;
  late Box<ElectricityPriceConfig> _priceConfigBox;

  // 初始化服务
  Future<void> init() async {
    // 初始化各Hive盒子
    _settlementRecordBox = await Hive.openBox<SettlementRecord>(
      'settlementRecordBox',
    );
    _generationDataBox = await Hive.openBox<PowerGenerationData>(
      'powerGenerationDataBox',
    );
    _priceConfigBox = await Hive.openBox<ElectricityPriceConfig>(
      'electricityPriceConfigBox',
    );
  }

  // 加载指定电站的结算记录
  List<SettlementRecord> loadSettlementRecords(String stationId) {
    return _settlementRecordBox.values
        .where((record) => record.stationId == stationId && !record.isDeleted)
        .toList()
      ..sort((a, b) => b.startMonth.compareTo(a.startMonth));
  }

  // 加载指定电站的发电数据
  List<PowerGenerationData> loadGenerationData(String stationId) {
    return _generationDataBox.values
        .where((data) => data.stationId == stationId && !data.isDeleted)
        .toList()
      ..sort((a, b) => a.yearMonth.compareTo(b.yearMonth));
  }

  // 加载指定电站的电价配置
  List<ElectricityPriceConfig> loadPriceConfigs(String stationId) {
    return _priceConfigBox.values
        .where((config) => config.stationId == stationId && !config.isDeleted)
        .toList();
  }

  // 验证日期区间
  bool isValidDateRange(String startMonth, String endMonth) {
    try {
      final start = DateTime.parse('$startMonth-01');
      final end = DateTime.parse('$endMonth-01');
      return start.isBefore(end) || start.isAtSameMomentAs(end);
    } catch (e) {
      return false;
    }
  }

  // 检查是否存在冲突的结算记录
  bool hasConflict(
    List<SettlementRecord> records,
    SettlementRecord newRecord, {
    dynamic excludeId,
  }) {
    for (var record in records) {
      // 排除当前正在编辑的记录
      if (excludeId != null && record.key == excludeId) {
        continue;
      }
      if (record.hasConflictWith(newRecord)) {
        return true;
      }
    }
    return false;
  }

  // 软删除结算记录
  Future<void> deleteRecord(SettlementRecord record) async {
    record.isDeleted = true;
    await record.save();
  }

  // 保存新的结算记录
  Future<void> saveNewRecord(SettlementRecord record) async {
    await _settlementRecordBox.add(record);
  }

  // 更新结算记录
  Future<void> updateRecord(SettlementRecord record) async {
    record.lastModifiedAt = DateTime.now();
    await record.save();
  }

  // 生成从开始月份到结束月份的所有月份列表
  List<String> getAllMonthsInRange(String startMonth, String endMonth) {
    List<String> months = [];
    DateTime start = DateTime.parse('$startMonth-01');
    DateTime end = DateTime.parse('$endMonth-01');
    DateTime current = DateTime(start.year, start.month);

    while (current.isBefore(end) || current.isAtSameMomentAs(end)) {
      months.add(DateFormat('yyyy-MM').format(current));
      current = DateTime(current.year, current.month + 1);
    }

    return months;
  }

  // 获取结算状态颜色
  Color getStatusColor(SettlementStatus status) {
    switch (status) {
      case SettlementStatus.pendingInvoice:
        return Colors.orange;
      case SettlementStatus.invoicedUnpaid:
        return Colors.blue;
      case SettlementStatus.invoicedPaid:
        return Colors.green;
    }
  }

  // 获取结算状态名称
  String getStatusName(SettlementStatus status) {
    switch (status) {
      case SettlementStatus.pendingInvoice:
        return '待开票';
      case SettlementStatus.invoicedUnpaid:
        return '已开票未收款';
      case SettlementStatus.invoicedPaid:
        return '已开票已收款';
    }
  }

  // 计算结算金额
  Map<String, double> calculateSettlement(
    double customerUsage,
    double gridExport,
    double customerPrice,
    double gridPrice,
  ) {
    final customerPayment = customerUsage * customerPrice;
    final gridPayment = gridExport * gridPrice;
    final totalPayment = customerPayment + gridPayment;
    final totalGeneration = customerUsage + gridExport;

    return {
      'customerPayment': customerPayment,
      'gridPayment': gridPayment,
      'totalPayment': totalPayment,
      'totalGeneration': totalGeneration,
    };
  }

  // 导出所有结算记录
  Future<String> exportAllSettlementRecords(String filePath) async {
    final allRecords = _settlementRecordBox.values
        .where((record) => !record.isDeleted)
        .toList();
    return await ImportExportUtils.exportSettlementRecordsToExcel(
      allRecords,
      filePath,
    );
  }

  // 导出指定电站的结算记录
  Future<String> exportStationSettlementRecords(
    String stationId,
    String filePath,
  ) async {
    final stationRecords = loadSettlementRecords(stationId);
    return await ImportExportUtils.exportSettlementRecordsToExcel(
      stationRecords,
      filePath,
    );
  }

  // 导入结算记录
  Future<Map<String, dynamic>> importSettlementRecords(File file) async {
    int importedCount = 0;
    int conflictCount = 0;
    int invalidCount = 0;

    try {
      final dataList = await ImportExportUtils.importSettlementRecordsFromExcel(
        file,
      );
      final existingRecords = _settlementRecordBox.values
          .where((record) => !record.isDeleted)
          .toList();

      for (var data in dataList) {
        // 验证必填字段
        if (data['stationId'].isEmpty ||
            data['startMonth'].isEmpty ||
            data['endMonth'].isEmpty) {
          invalidCount++;
          continue;
        }

        // 验证日期范围
        if (!isValidDateRange(data['startMonth'], data['endMonth'])) {
          invalidCount++;
          continue;
        }

        // 创建新记录
        final newRecord = SettlementRecord(
          stationId: data['stationId'],
          startMonth: data['startMonth'],
          endMonth: data['endMonth'],
          totalGeneration: data['totalGeneration'],
          customerUsage: data['customerUsage'],
          gridExport: data['gridExport'],
          customerPrice: data['customerPrice'],
          gridPrice: data['gridPrice'],
          customerPayment: data['customerPayment'],
          gridPayment: data['gridPayment'],
          totalPayment: data['totalPayment'],
          customerPaymentStatus: data['customerPaymentStatus'],
          gridPaymentStatus: data['gridPaymentStatus'],
          remark: data['remark'],
        );

        // 检查冲突
        if (hasConflict(existingRecords, newRecord)) {
          conflictCount++;
          continue;
        }

        // 保存记录
        await _settlementRecordBox.add(newRecord);
        importedCount++;
      }

      return {
        'success': true,
        'importedCount': importedCount,
        'conflictCount': conflictCount,
        'invalidCount': invalidCount,
      };
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  // 下载结算记录模板
  Future<void> downloadTemplate(String savePath) async {
    await ImportExportUtils.downloadSettlementRecordTemplate(savePath);
  }
}
