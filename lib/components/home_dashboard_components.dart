import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

// 数据卡片组件
class DataCard extends StatelessWidget {
  final String title;
  final double value;
  final String unit;
  final IconData icon;

  const DataCard({
    required this.title,
    required this.value,
    required this.unit,
    required this.icon,
    super.key,
  });

  String _formatNumber(double value, String unit) {
    if (unit.contains('元')) {
      return '¥${value.toStringAsFixed(2)}';
    } else if (unit.contains('kW')) {
      return '${value.toStringAsFixed(2)} $unit';
    } else {
      return '${value.toStringAsFixed(0)} $unit';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
                Icon(icon, size: 20, color: Theme.of(context).primaryColor),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _formatNumber(value, unit),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

// 电量分布饼图组件
// 修改EnergyDistributionChart组件中的百分比格式化方式
class EnergyDistributionChart extends StatelessWidget {
  final double totalGridExport;
  final double totalCustomerUsage;

  const EnergyDistributionChart({
    required this.totalGridExport,
    required this.totalCustomerUsage,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final total = totalGridExport + totalCustomerUsage;

    if (total == 0) {
      return const Center(child: Text('暂无数据'));
    }

    final gridExportPercent = totalGridExport / total;
    final customerUsagePercent = totalCustomerUsage / total;

    return PieChart(
      PieChartData(
        sections: [
          PieChartSectionData(
            value: gridExportPercent,
            color: const Color(0xFF0D9488),
            // 修改这里：将toStringAsFixed(0)改为toStringAsFixed(2)，保留两位小数
            title: '${(gridExportPercent * 100).toStringAsFixed(2)}%',
            radius: 80,
            titleStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          PieChartSectionData(
            value: customerUsagePercent,
            color: const Color(0xFF7DD3FC),
            // 修改这里：将toStringAsFixed(0)改为toStringAsFixed(2)，保留两位小数
            title: '${(customerUsagePercent * 100).toStringAsFixed(2)}%',
            radius: 80,
            titleStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
        centerSpaceRadius: 60,
        sectionsSpace: 2,
        borderData: FlBorderData(show: false),
        pieTouchData: PieTouchData(enabled: true),
      ),
    );
  }
}

// 待办事项列表组件
class PendingTasksList extends StatelessWidget {
  final List<Map<String, dynamic>> pendingTasks;

  const PendingTasksList({required this.pendingTasks, super.key});

  @override
  Widget build(BuildContext context) {
    if (pendingTasks.isEmpty) {
      return const Text('暂无待办事项', style: TextStyle(color: Colors.grey));
    }

    return SizedBox(
      height: 300,
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: pendingTasks.length,
        itemBuilder: (context, index) {
          final task = pendingTasks[index];
          Color taskColor;

          switch (task['type']) {
            case '客户电价配置':
            case '上网电价配置':
            case '电价配置': // 保留兼容旧类型
              taskColor = Colors.orange;
              break;
            case '发电数据':
              taskColor = Colors.blue;
              break;
            case '结算开票':
            case '结算登记':
              taskColor = Colors.red;
              break;
            default:
              taskColor = Colors.grey;
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: taskColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    task['message'],
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// 最近活动列表组件
class RecentActivitiesList extends StatelessWidget {
  final List<Map<String, dynamic>> recentActivities;

  const RecentActivitiesList({required this.recentActivities, super.key});

  @override
  Widget build(BuildContext context) {
    if (recentActivities.isEmpty) {
      return const Text('暂无活动记录', style: TextStyle(color: Colors.grey));
    }

    return SizedBox(
      height: 300,
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: recentActivities.length,
        itemBuilder: (context, index) {
          final activity = recentActivities[index];

          return Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${activity['name']} - ${activity['message']}',
                  style: const TextStyle(fontSize: 14),
                ),
                Text(
                  activity['time'].toString(),
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
