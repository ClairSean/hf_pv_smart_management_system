import 'dart:io';
import 'package:excel/excel.dart';
import 'package:flutter/services.dart';
import 'package:hf_pv_smart_management_system/models/power_station_data.dart';
import 'package:hf_pv_smart_management_system/models/price_config_data.dart';
import 'package:hf_pv_smart_management_system/models/power_generation_data.dart';
import 'package:hf_pv_smart_management_system/models/settlement_record_data.dart';
import 'package:intl/intl.dart';

class ImportExportUtils {
  static final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');

  // 导出为Excel（基于模板）
  static Future<String> exportToExcel(
    List<PowerStation> stations,
    String filePath,
  ) async {
    // 加载模板文件
    final byteData = await rootBundle.load(
      'lib/assets/templates/power_station_template.xlsx',
    );
    final excel = Excel.decodeBytes(byteData.buffer.asUint8List());
    final sheet = excel['电站信息'];

    // 清空模板中可能存在的数据行（从第三行开始）
    // 获取当前工作表的最大行数
    final maxRows = sheet.maxRows;
    // 从第三行开始删除所有行（如果有）
    if (maxRows > 2) {
      for (int i = maxRows - 1; i >= 2; i--) {
        sheet.removeRow(i);
      }
    }

    // 填充数据（从第三行开始，因为第一行是标题，第二行是表头）
    for (int row = 0; row < stations.length; row++) {
      final station = stations[row];
      final currentRow = row + 3; // Excel索引从0开始，第三行对应索引为2
      sheet.updateCell(CellIndex.indexByString('A$currentRow'), station.id);
      sheet.updateCell(CellIndex.indexByString('B$currentRow'), station.name);
      sheet.updateCell(
        CellIndex.indexByString('C$currentRow'),
        station.capacity,
      );
      sheet.updateCell(
        CellIndex.indexByString('D$currentRow'),
        _dateFormat.format(station.installationDate),
      );
      sheet.updateCell(
        CellIndex.indexByString('E$currentRow'),
        _dateFormat.format(station.gridConnectionDate),
      );
      sheet.updateCell(
        CellIndex.indexByString('F$currentRow'),
        station.inverterCount,
      );
      sheet.updateCell(
        CellIndex.indexByString('G$currentRow'),
        station.componentType,
      );
      sheet.updateCell(
        CellIndex.indexByString('H$currentRow'),
        station.componentCount,
      );
      sheet.updateCell(
        CellIndex.indexByString('I$currentRow'),
        station.expectedAnnualOutput,
      );
      sheet.updateCell(
        CellIndex.indexByString('J$currentRow'),
        station.address,
      );
      sheet.updateCell(
        CellIndex.indexByString('K$currentRow'),
        station.contactPerson,
      );
      sheet.updateCell(
        CellIndex.indexByString('L$currentRow'),
        station.contactNumber,
      );
    }

    // 保存文件
    final fileBytes = excel.encode();
    if (fileBytes != null) {
      final file = File(filePath);
      await file.writeAsBytes(fileBytes);
    }

    return filePath;
  }

  // 从Excel导入
  static Future<List<Map<String, dynamic>>> importFromExcel(File file) async {
    final bytes = await file.readAsBytes();
    final excel = Excel.decodeBytes(bytes);
    final sheet = excel['电站信息'];

    final List<Map<String, dynamic>> data = [];

    // 从第3行开始读取数据（跳过标题和表头）
    for (int i = 2; i < sheet.maxRows; i++) {
      final row = sheet.row(i);
      if (row.isNotEmpty && row[0]?.value != null) {
        data.add({
          'id': row[0]?.value?.toString().trim() ?? '',
          'name': row[1]?.value?.toString().trim() ?? '',
          'capacity': double.tryParse(row[2]?.value?.toString() ?? '0') ?? 0,
          'installationDate': _parseDate(row[3]?.value?.toString() ?? ''),
          'gridConnectionDate': _parseDate(row[4]?.value?.toString() ?? ''),
          'inverterCount': int.tryParse(row[5]?.value?.toString() ?? '0') ?? 0,
          'componentType': row[6]?.value?.toString().trim() ?? '',
          'componentCount': int.tryParse(row[7]?.value?.toString() ?? '0') ?? 0,
          'expectedAnnualOutput':
              double.tryParse(row[8]?.value?.toString() ?? '0') ?? 0,
          'address': row[9]?.value?.toString().trim() ?? '',
          'contactPerson': row[10]?.value?.toString().trim() ?? '',
          'contactNumber': row[11]?.value?.toString().trim() ?? '',
        });
      }
    }

    return data;
  }

  // 解析日期
  static DateTime _parseDate(String dateStr) {
    try {
      return _dateFormat.parse(dateStr.trim());
    } catch (e) {
      return DateTime.now();
    }
  }

  // 下载模板
  static Future<void> downloadTemplate(String savePath) async {
    const assetPath = 'lib/assets/templates/power_station_template.xlsx';

    final byteData = await rootBundle.load(assetPath);
    final file = File(savePath);
    await file.writeAsBytes(
      byteData.buffer.asUint8List(
        byteData.offsetInBytes,
        byteData.lengthInBytes,
      ),
    );
  }

  // 导出电价配置为Excel（基于模板）
  static Future<String> exportPriceConfigsToExcel(
    List<ElectricityPriceConfig> configs,
    String filePath,
  ) async {
    // 加载模板文件
    final byteData = await rootBundle.load(
      'lib/assets/templates/price_config_template.xlsx',
    );
    final excel = Excel.decodeBytes(byteData.buffer.asUint8List());
    final sheet = excel['电价配置'];

    // 清空模板中可能存在的数据行（从第三行开始）
    final maxRows = sheet.maxRows;
    if (maxRows > 2) {
      for (int i = maxRows - 1; i >= 2; i--) {
        sheet.removeRow(i);
      }
    }

    // 填充数据（从第三行开始，因为第一行是标题，第二行是表头）
    for (int row = 0; row < configs.length; row++) {
      final config = configs[row];
      final currentRow = row + 3; // Excel索引从0开始，第三行对应索引为2
      sheet.updateCell(
        CellIndex.indexByString('A$currentRow'),
        config.stationId,
      );
      sheet.updateCell(
        CellIndex.indexByString('B$currentRow'),
        config.priceType == PriceType.customer ? '客户电价' : '上网电价',
      );
      sheet.updateCell(
        CellIndex.indexByString('C$currentRow'),
        config.startMonth,
      );
      sheet.updateCell(
        CellIndex.indexByString('D$currentRow'),
        config.endMonth,
      );
      sheet.updateCell(CellIndex.indexByString('E$currentRow'), config.price);
      sheet.updateCell(
        CellIndex.indexByString('F$currentRow'),
        config.remark ?? '',
      );
    }

    // 保存文件
    final fileBytes = excel.encode();
    if (fileBytes != null) {
      final file = File(filePath);
      await file.writeAsBytes(fileBytes);
    }

    return filePath;
  }

  // 从Excel导入电价配置
  static Future<List<Map<String, dynamic>>> importPriceConfigsFromExcel(
    File file,
  ) async {
    final bytes = await file.readAsBytes();
    final excel = Excel.decodeBytes(bytes);
    final sheet = excel['电价配置'];

    final List<Map<String, dynamic>> data = [];

    // 从第3行开始读取数据（跳过标题和表头）
    for (int i = 2; i < sheet.maxRows; i++) {
      final row = sheet.row(i);
      if (row.isNotEmpty && row[0]?.value != null) {
        String priceTypeStr = row[1]?.value?.toString().trim() ?? '';
        PriceType priceType = priceTypeStr.contains('客户')
            ? PriceType.customer
            : PriceType.grid;

        data.add({
          'stationId': row[0]?.value?.toString().trim() ?? '',
          'priceType': priceType,
          'startMonth': row[2]?.value?.toString().trim() ?? '',
          'endMonth': row[3]?.value?.toString().trim() ?? '',
          'price': double.tryParse(row[4]?.value?.toString() ?? '0') ?? 0,
          'remark': row[5]?.value?.toString().trim(),
        });
      }
    }

    return data;
  }

  // 下载电价配置模板
  static Future<void> downloadPriceConfigTemplate(String savePath) async {
    const assetPath = 'lib/assets/templates/price_config_template.xlsx';

    final byteData = await rootBundle.load(assetPath);
    final file = File(savePath);
    await file.writeAsBytes(
      byteData.buffer.asUint8List(
        byteData.offsetInBytes,
        byteData.lengthInBytes,
      ),
    );
  }

  // 导出发电数据为Excel（基于模板）
  static Future<String> exportGenerationDataToExcel(
    List<PowerGenerationData> generationData,
    String filePath,
  ) async {
    // 加载模板文件
    final byteData = await rootBundle.load(
      'lib/assets/templates/power_generation_template.xlsx',
    );
    final excel = Excel.decodeBytes(byteData.buffer.asUint8List());
    final sheet = excel['发电数据'];

    // 清空模板中可能存在的数据行（从第三行开始）
    final maxRows = sheet.maxRows;
    if (maxRows > 2) {
      for (int i = maxRows - 1; i >= 2; i--) {
        sheet.removeRow(i);
      }
    }

    // 填充数据（从第三行开始，因为第一行是标题，第二行是表头）
    for (int row = 0; row < generationData.length; row++) {
      final data = generationData[row];
      final currentRow = row + 3; // Excel索引从0开始，第三行对应索引为2
      sheet.updateCell(CellIndex.indexByString('A$currentRow'), data.stationId);
      sheet.updateCell(CellIndex.indexByString('B$currentRow'), data.yearMonth);
      sheet.updateCell(
        CellIndex.indexByString('C$currentRow'),
        data.totalGeneration,
      );
      sheet.updateCell(
        CellIndex.indexByString('D$currentRow'),
        data.gridExport,
      );
      sheet.updateCell(
        CellIndex.indexByString('E$currentRow'),
        data.customerUsage,
      );
      sheet.updateCell(
        CellIndex.indexByString('F$currentRow'),
        data.remark ?? '',
      );
    }

    // 保存文件
    final fileBytes = excel.encode();
    if (fileBytes != null) {
      final file = File(filePath);
      await file.writeAsBytes(fileBytes);
    }

    return filePath;
  }

  // 从Excel导入发电数据
  static Future<List<Map<String, dynamic>>> importGenerationDataFromExcel(
    File file,
  ) async {
    final bytes = await file.readAsBytes();
    final excel = Excel.decodeBytes(bytes);
    final sheet = excel['发电数据'];

    final List<Map<String, dynamic>> data = [];

    // 从第3行开始读取数据（跳过标题和表头）
    for (int i = 2; i < sheet.maxRows; i++) {
      final row = sheet.row(i);
      if (row.isNotEmpty && row[0]?.value != null && row[1]?.value != null) {
        data.add({
          'stationId': row[0]?.value?.toString().trim() ?? '',
          'yearMonth': row[1]?.value?.toString().trim() ?? '',
          'totalGeneration':
              double.tryParse(row[2]?.value?.toString() ?? '0') ?? 0,
          'gridExport': double.tryParse(row[3]?.value?.toString() ?? '0') ?? 0,
          'customerUsage':
              double.tryParse(row[4]?.value?.toString() ?? '0') ?? 0,
          'remark': row[5]?.value?.toString().trim(),
        });
      }
    }

    return data;
  }

  // 下载发电数据模板
  static Future<void> downloadGenerationDataTemplate(String savePath) async {
    const assetPath = 'lib/assets/templates/power_generation_template.xlsx';

    final byteData = await rootBundle.load(assetPath);
    final file = File(savePath);
    await file.writeAsBytes(
      byteData.buffer.asUint8List(
        byteData.offsetInBytes,
        byteData.lengthInBytes,
      ),
    );
  }

  // 导出结算记录为Excel（基于模板）
  static Future<String> exportSettlementRecordsToExcel(
    List<SettlementRecord> records,
    String filePath,
  ) async {
    // 加载模板文件
    final byteData = await rootBundle.load(
      'lib/assets/templates/settlement_record_template.xlsx',
    );
    final excel = Excel.decodeBytes(byteData.buffer.asUint8List());
    final sheet = excel['结算记录'];

    // 清空模板中可能存在的数据行（从第三行开始）
    final maxRows = sheet.maxRows;
    if (maxRows > 2) {
      for (int i = maxRows - 1; i >= 2; i--) {
        sheet.removeRow(i);
      }
    }

    // 填充数据（从第三行开始，因为第一行是标题，第二行是表头）
    for (int row = 0; row < records.length; row++) {
      final record = records[row];
      final currentRow = row + 3; // Excel索引从0开始，第三行对应索引为2
      sheet.updateCell(
        CellIndex.indexByString('A$currentRow'),
        record.stationId,
      );
      sheet.updateCell(
        CellIndex.indexByString('B$currentRow'),
        record.startMonth,
      );
      sheet.updateCell(
        CellIndex.indexByString('C$currentRow'),
        record.endMonth,
      );
      sheet.updateCell(
        CellIndex.indexByString('D$currentRow'),
        record.totalGeneration,
      );
      sheet.updateCell(
        CellIndex.indexByString('E$currentRow'),
        record.customerUsage,
      );
      sheet.updateCell(
        CellIndex.indexByString('F$currentRow'),
        record.gridExport,
      );
      sheet.updateCell(
        CellIndex.indexByString('G$currentRow'),
        record.customerPrice,
      );
      sheet.updateCell(
        CellIndex.indexByString('H$currentRow'),
        record.gridPrice,
      );
      sheet.updateCell(
        CellIndex.indexByString('I$currentRow'),
        record.customerPayment,
      );
      sheet.updateCell(
        CellIndex.indexByString('J$currentRow'),
        record.gridPayment,
      );
      sheet.updateCell(
        CellIndex.indexByString('K$currentRow'),
        record.totalPayment,
      );
      sheet.updateCell(
        CellIndex.indexByString('L$currentRow'),
        _getStatusName(record.customerPaymentStatus),
      );
      sheet.updateCell(
        CellIndex.indexByString('M$currentRow'),
        _getStatusName(record.gridPaymentStatus),
      );
      sheet.updateCell(
        CellIndex.indexByString('N$currentRow'),
        record.remark ?? '',
      );
    }

    // 保存文件
    final fileBytes = excel.encode();
    if (fileBytes != null) {
      final file = File(filePath);
      await file.writeAsBytes(fileBytes);
    }

    return filePath;
  }

  // 从Excel导入结算记录
  static Future<List<Map<String, dynamic>>> importSettlementRecordsFromExcel(
    File file,
  ) async {
    final bytes = await file.readAsBytes();
    final excel = Excel.decodeBytes(bytes);
    final sheet = excel['结算记录'];

    final List<Map<String, dynamic>> data = [];

    // 从第3行开始读取数据（跳过标题和表头）
    for (int i = 2; i < sheet.maxRows; i++) {
      final row = sheet.row(i);
      if (row.isNotEmpty &&
          row[0]?.value != null &&
          row[1]?.value != null &&
          row[2]?.value != null) {
        data.add({
          'stationId': row[0]?.value?.toString().trim() ?? '',
          'startMonth': row[1]?.value?.toString().trim() ?? '',
          'endMonth': row[2]?.value?.toString().trim() ?? '',
          'totalGeneration':
              double.tryParse(row[3]?.value?.toString() ?? '0') ?? 0,
          'customerUsage':
              double.tryParse(row[4]?.value?.toString() ?? '0') ?? 0,
          'gridExport': double.tryParse(row[5]?.value?.toString() ?? '0') ?? 0,
          'customerPrice':
              double.tryParse(row[6]?.value?.toString() ?? '0') ?? 0,
          'gridPrice': double.tryParse(row[7]?.value?.toString() ?? '0') ?? 0,
          'customerPayment':
              double.tryParse(row[8]?.value?.toString() ?? '0') ?? 0,
          'gridPayment': double.tryParse(row[9]?.value?.toString() ?? '0') ?? 0,
          'totalPayment':
              double.tryParse(row[10]?.value?.toString() ?? '0') ?? 0,
          'customerPaymentStatus': _parseSettlementStatus(
            row[11]?.value?.toString() ?? '',
          ),
          'gridPaymentStatus': _parseSettlementStatus(
            row[12]?.value?.toString() ?? '',
          ),
          'remark': row[13]?.value?.toString().trim(),
        });
      }
    }

    return data;
  }

  // 下载结算记录模板
  static Future<void> downloadSettlementRecordTemplate(String savePath) async {
    const assetPath = 'lib/assets/templates/settlement_record_template.xlsx';

    final byteData = await rootBundle.load(assetPath);
    final file = File(savePath);
    await file.writeAsBytes(
      byteData.buffer.asUint8List(
        byteData.offsetInBytes,
        byteData.lengthInBytes,
      ),
    );
  }

  // 解析结算状态
  static SettlementStatus _parseSettlementStatus(String statusStr) {
    statusStr = statusStr.trim();
    if (statusStr.contains('待开票')) {
      return SettlementStatus.pendingInvoice;
    } else if (statusStr.contains('已开票未收款')) {
      return SettlementStatus.invoicedUnpaid;
    } else if (statusStr.contains('已开票已收款')) {
      return SettlementStatus.invoicedPaid;
    }
    return SettlementStatus.pendingInvoice; // 默认状态
  }

  // 获取结算状态名称
  static String _getStatusName(SettlementStatus status) {
    switch (status) {
      case SettlementStatus.pendingInvoice:
        return '待开票';
      case SettlementStatus.invoicedUnpaid:
        return '已开票未收款';
      case SettlementStatus.invoicedPaid:
        return '已开票已收款';
    }
  }
}
