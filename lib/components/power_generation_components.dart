import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:hf_pv_smart_management_system/models/power_generation_data.dart';

// 构建图例项
Widget buildLegendItem(String label, Color color) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8),
    child: Row(
      children: [
        Container(
          width: 16,
          height: 16,
          color: color,
          margin: const EdgeInsets.only(right: 4),
        ),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    ),
  );
}

// 构建自定义提示框
class PowerGenerationTooltip extends StatelessWidget {
  final PowerGenerationData data;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const PowerGenerationTooltip({
    super.key,
    required this.data,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('yyyy-MM-dd HH:mm:ss');
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${data.yearMonth.substring(0, 4)}年${data.yearMonth.substring(5, 7)}月',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Text(
              '总发电量: ${data.totalGeneration.toStringAsFixed(2)} kWh',
              style: const TextStyle(color: Colors.blue),
            ),
            Text(
              '上网电量: ${data.gridExport.toStringAsFixed(2)} kWh',
              style: const TextStyle(color: Colors.green),
            ),
            Text(
              '客户用电量: ${data.customerUsage.toStringAsFixed(2)} kWh',
              style: const TextStyle(color: Colors.red),
            ),
            if (data.remark != null && data.remark!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '备注: ${data.remark}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '创建时间: ${dateFormat.format(data.createdAt)}',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),
            if (data.lastModifiedAt != null)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  '修改时间: ${dateFormat.format(data.lastModifiedAt!)}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                ElevatedButton(
                  onPressed: onEdit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    textStyle: const TextStyle(fontSize: 12),
                  ),
                  child: const Text('修改'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: onDelete,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    textStyle: const TextStyle(fontSize: 12),
                  ),
                  child: const Text('删除'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// 发电数据编辑表单
class PowerGenerationForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController yearMonthController;
  final TextEditingController totalGenerationController;
  final TextEditingController gridExportController;
  final TextEditingController customerUsageController;
  final TextEditingController remarkController;
  final Function(BuildContext) onSelectDate;
  final bool isEdit;

  const PowerGenerationForm({
    super.key,
    required this.formKey,
    required this.yearMonthController,
    required this.totalGenerationController,
    required this.gridExportController,
    required this.customerUsageController,
    required this.remarkController,
    required this.onSelectDate,
    this.isEdit = false,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: yearMonthController,
              decoration: InputDecoration(
                labelText: '年月',
                hintText: '请输入yyyy-MM格式或点击选择',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: () => onSelectDate(context),
                ),
              ),
              readOnly: false,
              keyboardType: TextInputType.text,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return '请输入或选择年月';
                }
                if (!RegExp(r'^\d{4}-\d{2}$').hasMatch(value)) {
                  return '年月格式无效，请使用yyyy-MM格式';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: totalGenerationController,
              decoration: const InputDecoration(labelText: '总发电量（kWh）'),
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return '请输入总发电量';
                }
                if (double.tryParse(value) == null) {
                  return '请输入有效的数字';
                }
                if (double.parse(value) < 0) {
                  return '总发电量不能为负数';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: gridExportController,
              decoration: const InputDecoration(labelText: '上网电量（kWh）'),
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return '请输入上网电量';
                }
                if (double.tryParse(value) == null) {
                  return '请输入有效的数字';
                }
                if (double.parse(value) < 0) {
                  return '上网电量不能为负数';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: customerUsageController,
              decoration: const InputDecoration(
                labelText: '客户用电量（kWh）',
                helperText: '留空则自动计算（总发电量-上网电量）',
              ),
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              validator: (value) {
                if (value != null && value.isNotEmpty) {
                  if (double.tryParse(value) == null) {
                    return '请输入有效的数字';
                  }
                  if (double.parse(value) < 0) {
                    return '客户用电量不能为负数';
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: remarkController,
              decoration: const InputDecoration(labelText: '备注'),
              maxLines: 3,
              maxLength: 200,
            ),
          ],
        ),
      ),
    );
  }
}

// 发电数据柱状图
class PowerGenerationChart extends StatelessWidget {
  final List<PowerGenerationData> filteredDataList;
  final int? hoveredIndex;
  final Offset tooltipPosition;
  final Function(FlTouchEvent, BarTouchResponse?) touchCallback;
  final Function() onExit;
  final Function(PowerGenerationData) onEditData;
  final Function(int) onDeleteData;
  final double maxValue;

  const PowerGenerationChart({
    super.key,
    required this.filteredDataList,
    this.hoveredIndex,
    required this.tooltipPosition,
    required this.touchCallback,
    required this.onExit,
    required this.onEditData,
    required this.onDeleteData,
    required this.maxValue,
  });

  @override
  Widget build(BuildContext context) {
    if (filteredDataList.isEmpty) {
      return const Expanded(child: Center(child: Text('暂无数据')));
    }

    final double barWidth = 20;
    final List<BarChartGroupData> barGroups = [];

    for (int i = 0; i < filteredDataList.length; i++) {
      final data = filteredDataList[i];

      barGroups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: data.totalGeneration,
              color: Colors.blue,
              width: barWidth,
            ),
            BarChartRodData(
              toY: data.gridExport,
              color: Colors.green,
              width: barWidth,
            ),
            BarChartRodData(
              toY: data.customerUsage,
              color: Colors.red,
              width: barWidth,
            ),
          ],
          showingTooltipIndicators: const [],
        ),
      );
    }

    return Expanded(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                buildLegendItem('总发电量', Colors.blue),
                buildLegendItem('上网电量', Colors.green),
                buildLegendItem('客户用电量', Colors.red),
              ],
            ),
          ),
          Expanded(
            child: MouseRegion(
              onExit: (_) => onExit(),
              child: Stack(
                children: [
                  BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: maxValue * 1.1,
                      barTouchData: BarTouchData(
                        enabled: true,
                        touchCallback: touchCallback,
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                              null,
                        ),
                      ),
                      titlesData: FlTitlesData(
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              final index = value.toInt();
                              if (index >= 0 &&
                                  index < filteredDataList.length) {
                                return Text(
                                  '${filteredDataList[index].yearMonth.substring(5, 7)}月',
                                  style: const TextStyle(fontSize: 12),
                                );
                              }
                              return const Text('');
                            },
                            reservedSize: 40,
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              return Text(
                                value.toStringAsFixed(0),
                                style: const TextStyle(fontSize: 12),
                              );
                            },
                            reservedSize: 40,
                          ),
                        ),
                        rightTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      borderData: FlBorderData(
                        show: true,
                        border: const Border(
                          top: BorderSide.none,
                          right: BorderSide.none,
                          left: BorderSide(width: 1),
                          bottom: BorderSide(width: 1),
                        ),
                      ),
                      barGroups: barGroups,
                    ),
                  ),
                  if (hoveredIndex != null &&
                      hoveredIndex! < filteredDataList.length)
                    Positioned(
                      left: tooltipPosition.dx,
                      top: tooltipPosition.dy,
                      child: PowerGenerationTooltip(
                        data: filteredDataList[hoveredIndex!],
                        onEdit: () =>
                            onEditData(filteredDataList[hoveredIndex!]),
                        onDelete: () =>
                            onDeleteData(filteredDataList[hoveredIndex!].key),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [Text('电量(kWh)', style: TextStyle(fontSize: 14))],
            ),
          ),
        ],
      ),
    );
  }
}
