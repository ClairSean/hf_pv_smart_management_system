import 'package:hive_flutter/hive_flutter.dart';
import '../../models/power_station_data.dart';
import '../../models/price_config_data.dart';
import '../../models/power_generation_data.dart';
import '../../models/settlement_record_data.dart';

class HomeDashboardService {
  // 使用getter方法懒加载盒子，确保在使用时盒子已经打开
  Box<PowerStation> get _powerStationBox =>
      Hive.box<PowerStation>('powerStationBox');
  Box<ElectricityPriceConfig> get _electricityPriceConfigBox =>
      Hive.box<ElectricityPriceConfig>('electricityPriceConfigBox');
  Box<PowerGenerationData> get _powerGenerationDataBox =>
      Hive.box<PowerGenerationData>('powerGenerationDataBox');
  Box<SettlementRecord> get _settlementRecordBox =>
      Hive.box<SettlementRecord>('settlementRecordBox');

  // 加载仪表盘数据
  Map<String, double> loadDashboardData() {
    try {
      // 1. 获取所有未删除的电站
      final allStations = _powerStationBox.values
          .where((station) => station.isDeleted != true)
          .toList();
      // 如果没有电站数据，返回默认值
      if (allStations.isEmpty) {
        return _getDefaultDashboardData();
      }

      // 2. 获取未删除电站的ID列表
      final activeStationIds = allStations.map((station) => station.id).toSet();
      // 3. 获取与未删除电站关联的发电数据
      final allGenerationData = _powerGenerationDataBox.values
          .where(
            (data) =>
                !data.isDeleted && activeStationIds.contains(data.stationId),
          )
          .toList();
      // 4. 获取与未删除电站关联的结算记录
      final allSettlementRecords = _settlementRecordBox.values
          .where(
            (record) =>
                !record.isDeleted &&
                activeStationIds.contains(record.stationId),
          )
          .toList();
      print(allSettlementRecords);
      // 5. 精确计算上月年月字符串
      final now = DateTime.now();
      final currentYear = now.year;
      final lastMonth = now.month > 1 ? now.month - 1 : 12;
      final lastMonthYear = now.month > 1 ? now.year : now.year - 1;
      final lastMonthStr =
          '$lastMonthYear-${lastMonth.toString().padLeft(2, '0')}';

      // 6. 初始化统计数据
      double lastMonthTotalGeneration = 0.0;
      double currentYearTotalGeneration = 0.0;
      double totalGridExport = 0.0;
      double totalCustomerUsage = 0.0;

      // 7. 遍历发电数据进行统计
      for (var data in allGenerationData) {
        // 累加上月发电量
        if (data.yearMonth == lastMonthStr) {
          lastMonthTotalGeneration += data.totalGeneration;
        }

        // 累加本年累计发电量
        if (data.yearMonth.startsWith(currentYear.toString())) {
          currentYearTotalGeneration += data.totalGeneration;
        }

        // 累加总上网电量和总客户用电量
        totalGridExport += data.gridExport;
        totalCustomerUsage += data.customerUsage;
      }

      // 8. 计算活跃电站数量和总装机容量
      int activeStationCount = allStations.length;
      double totalCapacity = 0.0;

      for (var station in allStations) {
        try {
          totalCapacity += station.capacity;
        } catch (e) {
          // 如果容量不是有效数字，跳过
        }
      }

      // 9. 计算待结算和已结算金额
      double pendingSettlementAmount = 0.0;
      double settledAmount = 0.0;

      for (var record in allSettlementRecords) {
        if (record.isDeleted) {
          continue;
        }

        // 计算待结算金额：未收款客户电费 + 未收款上网电费
        if (record.customerPaymentStatus == SettlementStatus.pendingInvoice ||
            record.customerPaymentStatus == SettlementStatus.invoicedUnpaid) {
          pendingSettlementAmount += record.customerPayment;
        }

        if (record.gridPaymentStatus == SettlementStatus.pendingInvoice ||
            record.gridPaymentStatus == SettlementStatus.invoicedUnpaid) {
          pendingSettlementAmount += record.gridPayment;
        }

        // 计算已结算金额：已收款客户电费 + 已收款上网电费
        if (record.customerPaymentStatus == SettlementStatus.invoicedPaid) {
          settledAmount += record.customerPayment;
        }

        if (record.gridPaymentStatus == SettlementStatus.invoicedPaid) {
          settledAmount += record.gridPayment;
        }
      }

      // 10. 返回计算结果
      return {
        'lastMonthTotalGeneration': lastMonthTotalGeneration,
        'currentYearTotalGeneration': currentYearTotalGeneration,
        'totalGridExport': totalGridExport,
        'totalCustomerUsage': totalCustomerUsage,
        'activeStationCount': activeStationCount.toDouble(),
        'totalCapacity': totalCapacity,
        'pendingSettlementAmount': pendingSettlementAmount,
        'settledAmount': settledAmount,
      };
    } catch (e) {
      // 如果发生任何异常，返回默认值并打印错误信息
      print('加载仪表盘数据时发生错误: $e');
      return _getDefaultDashboardData();
    }
  }

  // 提供默认数据的辅助方法
  Map<String, double> _getDefaultDashboardData() {
    return {
      'lastMonthTotalGeneration': 0.0,
      'currentYearTotalGeneration': 0.0,
      'totalGridExport': 0.0,
      'totalCustomerUsage': 0.0,
      'activeStationCount': 0.0,
      'totalCapacity': 0.0,
      'pendingSettlementAmount': 0.0,
      'settledAmount': 0.0,
    };
  }

  // 加载待办事项
  List<Map<String, dynamic>> loadPendingTasks() {
    List<Map<String, dynamic>> pendingTasks = [];
    final allStations = _powerStationBox.values
        .where((station) => station.isDeleted != true)
        .toList();

    // 获取未删除电站的ID列表
    final activeStationIds = allStations.map((station) => station.id).toSet();

    // 只获取与未删除电站关联的电价配置
    final allPriceConfigs = _electricityPriceConfigBox.values
        .where(
          (config) =>
              !config.isDeleted && activeStationIds.contains(config.stationId),
        )
        .toList();
    // 只获取与未删除电站关联的发电数据
    final allGenerationData = _powerGenerationDataBox.values
        .where(
          (data) =>
              !data.isDeleted && activeStationIds.contains(data.stationId),
        )
        .toList();

    // 只获取与未删除电站关联的结算记录
    final allSettlementRecords = _settlementRecordBox.values
        .where(
          (record) =>
              !record.isDeleted && activeStationIds.contains(record.stationId),
        )
        .toList();

    // 获取当前年月
    final now = DateTime.now();
    final currentYear = now.year;
    final currentMonth = now.month;

    // 检查待配置电价
    for (var station in allStations) {
      try {
        // 解析并网日期
        final gridConnectionDate = station.gridConnectionDate;

        // 从并网日期到上个月检查每个月
        for (int year = gridConnectionDate.year; year <= currentYear; year++) {
          int startMonth = (year == gridConnectionDate.year)
              ? gridConnectionDate.month
              : 1;
          int endMonth = (year == currentYear) ? currentMonth - 1 : 12;

          for (int month = startMonth; month <= endMonth; month++) {
            final monthStr = '$year-${month.toString().padLeft(2, '0')}';

            // 分别检查客户电价配置
            bool hasCustomerPriceConfig = allPriceConfigs.any(
              (config) =>
                  config.stationId == station.id &&
                  config.priceType == PriceType.customer &&
                  config.startMonth.compareTo(monthStr) <= 0 &&
                  config.endMonth.compareTo(monthStr) >= 0,
            );

            // 如果没有客户电价配置，添加待办事项
            if (!hasCustomerPriceConfig) {
              pendingTasks.add({
                'type': '客户电价配置',
                'station': station.name,
                'month': monthStr,
                'message': '${station.name} $monthStr 未配置客户电价',
              });
            }

            // 分别检查上网电价配置
            bool hasGridPriceConfig = allPriceConfigs.any(
              (config) =>
                  config.stationId == station.id &&
                  config.priceType == PriceType.grid &&
                  config.startMonth.compareTo(monthStr) <= 0 &&
                  config.endMonth.compareTo(monthStr) >= 0,
            );

            // 如果没有上网电价配置，添加待办事项
            if (!hasGridPriceConfig) {
              pendingTasks.add({
                'type': '上网电价配置',
                'station': station.name,
                'month': monthStr,
                'message': '${station.name} $monthStr 未配置上网电价',
              });
            }
          }
        }
      } catch (e) {
        // 日期解析失败，跳过
      }
    }

    // 检查待录入发电数据
    for (var station in allStations) {
      try {
        // 解析并网日期
        final gridConnectionDate = station.gridConnectionDate;

        // 从并网日期到上个月检查每个月
        for (int year = gridConnectionDate.year; year <= currentYear; year++) {
          int startMonth = (year == gridConnectionDate.year)
              ? gridConnectionDate.month
              : 1;
          int endMonth = (year == currentYear) ? currentMonth - 1 : 12;

          for (int month = startMonth; month <= endMonth; month++) {
            final monthStr = '$year-${month.toString().padLeft(2, '0')}';

            // 检查是否有发电数据
            bool hasGenerationData = allGenerationData.any(
              (data) =>
                  data.stationId == station.id && data.yearMonth == monthStr,
            );

            if (!hasGenerationData) {
              pendingTasks.add({
                'type': '发电数据',
                'station': station.name,
                'month': monthStr,
                'message': '${station.name} $monthStr 未录入发电数据',
              });
            }
          }
        }
      } catch (e) {
        // 日期解析失败，跳过
      }
    }
    // 检查未完成结算登记
    for (var station in allStations) {
      try {
        // 解析并网日期
        final gridConnectionDate = station.gridConnectionDate;

        // 从并网日期到上个月检查每个月
        for (int year = gridConnectionDate.year; year <= currentYear; year++) {
          int startMonth = (year == gridConnectionDate.year)
              ? gridConnectionDate.month
              : 1;
          int endMonth = (year == currentYear) ? currentMonth - 1 : 12;

          for (int month = startMonth; month <= endMonth; month++) {
            final monthStr = '$year-${month.toString().padLeft(2, '0')}';

            // 查找包含该月份的结算记录
            final relevantSettlementRecords = allSettlementRecords
                .where(
                  (record) =>
                      record.stationId == station.id &&
                      record.startMonth.compareTo(monthStr) <= 0 &&
                      record.endMonth.compareTo(monthStr) >= 0,
                )
                .toList();

            // 情况1：没有该月份的结算记录
            if (relevantSettlementRecords.isEmpty) {
              pendingTasks.add({
                'type': '结算登记',
                'station': station.name,
                'month': monthStr,
                'message': '${station.name} $monthStr 未登记结算记录',
              });
            } else {
              // 情况2：有结算记录，但客户电费状态处于待开票或已开票未收款
              for (var record in relevantSettlementRecords) {
                if (record.customerPaymentStatus ==
                        SettlementStatus.pendingInvoice ||
                    record.customerPaymentStatus ==
                        SettlementStatus.invoicedUnpaid) {
                  pendingTasks.add({
                    'type': '结算开票',
                    'station': station.name,
                    'period': '${record.startMonth} 至 ${record.endMonth}',
                    'message':
                        '${station.name} ${record.startMonth} 至 ${record.endMonth} 客户电费待完成',
                  });
                }

                // 情况3：有结算记录，但上网电费状态处于待开票或已开票未收款
                if (record.gridPaymentStatus ==
                        SettlementStatus.pendingInvoice ||
                    record.gridPaymentStatus ==
                        SettlementStatus.invoicedUnpaid) {
                  pendingTasks.add({
                    'type': '结算开票',
                    'station': station.name,
                    'period': '${record.startMonth} 至 ${record.endMonth}',
                    'message':
                        '${station.name} ${record.startMonth} 至 ${record.endMonth} 上网电费待完成',
                  });
                }
              }
            }
          }
        }
      } catch (e) {
        // 日期解析失败，跳过
      }
    }
    return pendingTasks;
  }

  // 加载最近活动
  List<Map<String, dynamic>> loadRecentActivities() {
    List<Map<String, dynamic>> recentActivities = [];
    final allStations = _powerStationBox.values
        .where((station) => station.isDeleted != true)
        .toList();

    // 获取未删除电站的ID列表
    final activeStationIds = allStations.map((station) => station.id).toSet();

    // 只获取与未删除电站关联的发电数据
    final allGenerationData = _powerGenerationDataBox.values
        .where(
          (data) =>
              !data.isDeleted && activeStationIds.contains(data.stationId),
        )
        .toList();

    // 只获取与未删除电站关联的结算记录
    final allSettlementRecords = _settlementRecordBox.values
        .where(
          (record) =>
              !record.isDeleted && activeStationIds.contains(record.stationId),
        )
        .toList();

    // 获取最近修改的电站信息
    for (var station in allStations) {
      recentActivities.add({
        'type': '电站信息',
        'action': '更新',
        'name': station.name,
        'time': station.createdAt,
        'message': '电站信息更新',
      });
    }

    // 获取最新录入的发电数据
    for (var data in allGenerationData) {
      // 查找对应电站名称
      final station = allStations.firstWhere(
        (s) => s.id.toString() == data.stationId,
      );

      recentActivities.add({
        'type': '发电数据',
        'action': '录入',
        'name': station.name,
        'time': data.createdAt,
        'message': '${data.yearMonth} 发电数据录入',
      });
    }

    // 获取最近更新的结算记录
    for (var record in allSettlementRecords) {
      // 查找对应电站名称
      final station = allStations.firstWhere((s) => s.id == record.stationId);

      String statusText = '';
      switch (record.customerPaymentStatus) {
        case SettlementStatus.pendingInvoice:
          statusText = '待开票';
          break;
        case SettlementStatus.invoicedUnpaid:
          statusText = '已开票未收款';
          break;
        case SettlementStatus.invoicedPaid:
          statusText = '已开票已收款';
          break;
      }

      // 注意：SettlementRecord类可能没有updatedAt字段，使用createdAt替代
      recentActivities.add({
        'type': '结算记录',
        'action': '更新',
        'name': station.name,
        'time': record.createdAt, // 使用createdAt替代
        'message':
            '${record.startMonth} 至 ${record.endMonth} 结算状态更新为 $statusText',
      });
    }

    // 按时间排序，取最近20条
    recentActivities.sort((a, b) => b['time'].compareTo(a['time']));
    if (recentActivities.length > 20) {
      recentActivities = recentActivities.sublist(0, 20);
    }

    return recentActivities;
  }
}
