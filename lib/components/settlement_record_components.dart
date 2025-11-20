import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:hf_pv_smart_management_system/models/settlement_record_data.dart';
import 'package:hf_pv_smart_management_system/models/power_station_data.dart';
import 'package:hf_pv_smart_management_system/models/power_generation_data.dart';
import 'package:hf_pv_smart_management_system/models/price_config_data.dart';
import 'package:hf_pv_smart_management_system/services/settlement_record_service.dart';

class SettlementRecordForm extends StatefulWidget {
  final PowerStation selectedStation;
  final List<PowerGenerationData> generationDataList;
  final List<ElectricityPriceConfig> priceConfigs;
  final SettlementRecord? record;
  final Function(SettlementRecord) onSubmit;
  final bool Function(SettlementRecord)
  hasConflict; // 修复类型定义为接受 SettlementRecord 并返回 bool

  const SettlementRecordForm({
    super.key,
    required this.selectedStation,
    required this.generationDataList,
    required this.priceConfigs,
    this.record,
    required this.onSubmit,
    required this.hasConflict,
  });

  @override
  State<SettlementRecordForm> createState() => _SettlementRecordFormState();
}

class _SettlementRecordFormState extends State<SettlementRecordForm> {
  // 临时状态变量
  late String tempStartMonth;
  late String tempEndMonth;
  late TextEditingController tempTotalGenerationController;
  late TextEditingController tempGridExportController;
  late TextEditingController tempCustomerUsageController;
  late TextEditingController tempCustomerPriceController;
  late TextEditingController tempGridPriceController;
  late TextEditingController tempCustomerPaymentController;
  late TextEditingController tempGridPaymentController;
  late TextEditingController tempTotalPaymentController;
  late TextEditingController tempRemarkController;
  late SettlementStatus tempCustomerPaymentStatus;
  late SettlementStatus tempGridPaymentStatus;
  final tempFormKey = GlobalKey<FormState>();

  final service = SettlementRecordService();

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    // 如果是编辑模式，使用现有记录的值；否则使用默认值
    if (widget.record != null) {
      tempStartMonth = widget.record!.startMonth;
      tempEndMonth = widget.record!.endMonth;
      tempTotalGenerationController = TextEditingController(
        text: widget.record!.totalGeneration.toString(),
      );
      tempGridExportController = TextEditingController(
        text: widget.record!.gridExport.toString(),
      );
      tempCustomerUsageController = TextEditingController(
        text: widget.record!.customerUsage.toString(),
      );
      tempCustomerPriceController = TextEditingController(
        text: widget.record!.customerPrice.toString(),
      );
      tempGridPriceController = TextEditingController(
        text: widget.record!.gridPrice.toString(),
      );
      tempCustomerPaymentController = TextEditingController(
        text: widget.record!.customerPayment.toString(),
      );
      tempGridPaymentController = TextEditingController(
        text: widget.record!.gridPayment.toString(),
      );
      tempTotalPaymentController = TextEditingController(
        text: widget.record!.totalPayment.toString(),
      );
      tempRemarkController = TextEditingController(
        text: widget.record!.remark ?? '',
      );
      tempCustomerPaymentStatus = widget.record!.customerPaymentStatus;
      tempGridPaymentStatus = widget.record!.gridPaymentStatus;
    } else {
      // 设置默认值
      final now = DateTime.now();
      final formattedMonth = DateFormat('yyyy-MM').format(now);
      tempStartMonth = formattedMonth;
      tempEndMonth = formattedMonth;
      tempTotalGenerationController = TextEditingController();
      tempGridExportController = TextEditingController();
      tempCustomerUsageController = TextEditingController();
      tempCustomerPriceController = TextEditingController();
      tempGridPriceController = TextEditingController();
      tempCustomerPaymentController = TextEditingController();
      tempGridPaymentController = TextEditingController();
      tempTotalPaymentController = TextEditingController();
      tempRemarkController = TextEditingController();
      tempCustomerPaymentStatus = SettlementStatus.pendingInvoice;
      tempGridPaymentStatus = SettlementStatus.pendingInvoice;
    }
  }

  // 日期选择
  Future<void> selectTempDate(BuildContext context, bool isStart) async {
    DateTime initialDate = widget.record != null
        ? DateTime.parse('${isStart ? tempStartMonth : tempEndMonth}-01')
        : DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(initialDate.year - 5),
      lastDate: DateTime(initialDate.year + 5),
      initialEntryMode: DatePickerEntryMode.calendar,
      locale: const Locale('zh', 'CN'),
    );

    if (picked != null) {
      final formattedDate = DateFormat('yyyy-MM').format(picked);
      setState(() {
        if (isStart) {
          tempStartMonth = formattedDate;
        } else {
          tempEndMonth = formattedDate;
        }
      });
    }
  }

  // 结算计算
  void calculateTempSettlement() {
    if (tempCustomerUsageController.text.isEmpty ||
        tempGridExportController.text.isEmpty ||
        tempCustomerPriceController.text.isEmpty ||
        tempGridPriceController.text.isEmpty) {
      return;
    }

    try {
      final customerUsage = double.parse(tempCustomerUsageController.text);
      final gridExport = double.parse(tempGridExportController.text);
      final customerPrice = double.parse(tempCustomerPriceController.text);
      final gridPrice = double.parse(tempGridPriceController.text);

      final result = service.calculateSettlement(
        customerUsage,
        gridExport,
        customerPrice,
        gridPrice,
      );

      tempCustomerPaymentController.text = result['customerPayment']!
          .toStringAsFixed(2);
      tempGridPaymentController.text = result['gridPayment']!.toStringAsFixed(
        2,
      );
      tempTotalPaymentController.text = result['totalPayment']!.toStringAsFixed(
        2,
      );
      tempTotalGenerationController.text = result['totalGeneration']!
          .toStringAsFixed(2);
    } catch (e) {
      // 输入无效时不做处理
    }
  }

  // 关联发电数据
  void linkTempGenerationData() {
    if (tempStartMonth.isEmpty || tempEndMonth.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('请先选择结算周期')));
      return;
    }

    // 验证日期区间
    if (!service.isValidDateRange(tempStartMonth, tempEndMonth)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('结算周期无效，请检查起止日期')));
      return;
    }

    // 生成从开始月份到结束月份的所有月份列表
    List<String> allMonthsInRange = service.getAllMonthsInRange(
      tempStartMonth,
      tempEndMonth,
    );

    // 检查发电数据缺失的月份
    List<String> missingGenerationMonths = [];
    for (var month in allMonthsInRange) {
      bool hasData = widget.generationDataList.any(
        (data) => data.yearMonth == month && !data.isDeleted,
      );
      if (!hasData) {
        missingGenerationMonths.add(month);
      }
    }

    // 如果有发电数据缺失，弹窗提示
    if (missingGenerationMonths.isNotEmpty) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('发电数据缺失'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('以下月份的发电数据缺失：'),
                  const SizedBox(height: 8.0),
                  Text(missingGenerationMonths.join('、')),
                  const SizedBox(height: 16.0),
                  Text('请先前往发电数据模块补充数据后再进行关联。'),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(); // 关闭提示弹窗
                },
                child: const Text('我知道了'),
              ),
            ],
          );
        },
      );
      return; // 不填充任何电量数据
    }

    // 从发电数据中查找并关联对应周期的数据
    final filteredData = widget.generationDataList.where((data) {
      return data.yearMonth.compareTo(tempStartMonth) >= 0 &&
          data.yearMonth.compareTo(tempEndMonth) <= 0 &&
          !data.isDeleted;
    }).toList();

    // 计算总发电量、上网电量和客户用电量
    double totalGeneration = 0;
    double gridExport = 0;
    double customerUsage = 0;

    for (var data in filteredData) {
      totalGeneration += data.totalGeneration;
      gridExport += data.gridExport;
      customerUsage += data.customerUsage;
    }

    setState(() {
      tempTotalGenerationController.text = totalGeneration.toStringAsFixed(2);
      tempGridExportController.text = gridExport.toStringAsFixed(2);
      tempCustomerUsageController.text = customerUsage.toStringAsFixed(2);
    });

    // 检查电价配置缺失的月份
    List<String> missingCustomerPriceMonths = [];
    List<String> missingGridPriceMonths = [];
    for (var month in allMonthsInRange) {
      bool hasCustomerPrice = widget.priceConfigs.any(
        (config) =>
            config.priceType == PriceType.customer &&
            config.startMonth.compareTo(month) <= 0 &&
            (config.endMonth.isEmpty ||
                config.endMonth.compareTo(month) >= 0) &&
            !config.isDeleted,
      );
      if (!hasCustomerPrice) {
        missingCustomerPriceMonths.add(month);
      }

      bool hasGridPrice = widget.priceConfigs.any(
        (config) =>
            config.priceType == PriceType.grid &&
            config.startMonth.compareTo(month) <= 0 &&
            (config.endMonth.isEmpty ||
                config.endMonth.compareTo(month) >= 0) &&
            !config.isDeleted,
      );
      if (!hasGridPrice) {
        missingGridPriceMonths.add(month);
      }
    }

    // 合并电价缺失信息
    String missingPriceMessage = '';
    if (missingCustomerPriceMonths.isNotEmpty) {
      missingPriceMessage +=
          '客户电价配置缺失月份：${missingCustomerPriceMonths.join('、')}\n';
    }
    if (missingGridPriceMonths.isNotEmpty) {
      missingPriceMessage += '上网电价配置缺失月份：${missingGridPriceMonths.join('、')}\n';
    }

    // 如果有电价配置缺失，弹窗提示
    if (missingPriceMessage.isNotEmpty) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('电价配置缺失'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(missingPriceMessage),
                  const SizedBox(height: 16.0),
                  Text('请先前往电价配置模块补充数据后再进行关联。'),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(); // 关闭提示弹窗
                },
                child: const Text('我知道了'),
              ),
            ],
          );
        },
      );
      // 清除电价相关字段
      setState(() {
        tempCustomerPriceController.clear();
        tempGridPriceController.clear();
        tempCustomerPaymentController.clear();
        tempGridPaymentController.clear();
        tempTotalPaymentController.clear();
      });
      return;
    }

    // 尝试获取当前有效的电价配置
    try {
      // 获取客户电价
      final customerPriceConfig = widget.priceConfigs
          .where(
            (config) =>
                config.priceType == PriceType.customer &&
                config.startMonth.compareTo(tempEndMonth) <= 0 &&
                (config.endMonth.isEmpty ||
                    config.endMonth.compareTo(tempStartMonth) >= 0) &&
                !config.isDeleted,
          )
          .reduce(
            (curr, next) =>
                curr.startMonth.compareTo(next.startMonth) > 0 ? curr : next,
          );

      // 获取上网电价
      final gridPriceConfig = widget.priceConfigs
          .where(
            (config) =>
                config.priceType == PriceType.grid &&
                config.startMonth.compareTo(tempEndMonth) <= 0 &&
                (config.endMonth.isEmpty ||
                    config.endMonth.compareTo(tempStartMonth) >= 0) &&
                !config.isDeleted,
          )
          .reduce(
            (curr, next) =>
                curr.startMonth.compareTo(next.startMonth) > 0 ? curr : next,
          );

      setState(() {
        tempCustomerPriceController.text = customerPriceConfig.price
            .toStringAsFixed(4);

        tempGridPriceController.text = gridPriceConfig.price.toStringAsFixed(4);
      });

      // 自动计算结算金额
      calculateTempSettlement();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('获取电价配置失败，请手动输入')));
    }
  }

  // 提交表单
  void _submitForm() {
    // 验证表单
    if (tempStartMonth.isEmpty || tempEndMonth.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('请选择结算周期')));
      return;
    }

    if (!service.isValidDateRange(tempStartMonth, tempEndMonth)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('结算周期无效，请检查起止日期')));
      return;
    }

    if (tempTotalGenerationController.text.isEmpty ||
        tempGridExportController.text.isEmpty ||
        tempCustomerUsageController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('请先关联发电数据')));
      return;
    }

    if (tempCustomerPaymentController.text.isEmpty ||
        tempGridPaymentController.text.isEmpty ||
        tempTotalPaymentController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('请先计算结算金额')));
      return;
    }

    try {
      // 创建新记录或更新记录
      final newRecord = SettlementRecord(
        stationId: widget.selectedStation.id,
        startMonth: tempStartMonth,
        endMonth: tempEndMonth,
        totalGeneration: double.parse(tempTotalGenerationController.text),
        customerUsage: double.parse(tempCustomerUsageController.text),
        gridExport: double.parse(tempGridExportController.text),
        customerPrice: double.parse(tempCustomerPriceController.text),
        gridPrice: double.parse(tempGridPriceController.text),
        customerPayment: double.parse(tempCustomerPaymentController.text),
        gridPayment: double.parse(tempGridPaymentController.text),
        totalPayment: double.parse(tempTotalPaymentController.text),
        customerPaymentStatus: tempCustomerPaymentStatus,
        gridPaymentStatus: tempGridPaymentStatus,
        remark: tempRemarkController.text.isEmpty
            ? null
            : tempRemarkController.text,
      );

      // 检查是否存在时间冲突的结算记录
      if (widget.hasConflict(newRecord)) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('存在时间冲突的结算记录，请重新选择周期')));
        return;
      }

      // 提交记录
      widget.onSubmit(newRecord);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('保存失败：$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: tempFormKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16.0),

          // 使用Row实现双列布局
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 左侧列 - 包含主要数据输入和计算部分
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 起止月份选择
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('开始月份:'),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      readOnly: false,
                                      decoration: InputDecoration(
                                        hintText: 'YYYY-MM',
                                        suffixIcon: IconButton(
                                          icon: const Icon(
                                            Icons.calendar_today,
                                          ),
                                          onPressed: () async {
                                            await selectTempDate(context, true);
                                          },
                                        ),
                                      ),
                                      onChanged: (value) {
                                        setState(() {
                                          tempStartMonth = value;
                                        });
                                      },
                                      controller:
                                          TextEditingController(
                                              text: tempStartMonth,
                                            )
                                            ..selection =
                                                TextSelection.collapsed(
                                                  offset: tempStartMonth.length,
                                                ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16.0),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('结束月份:'),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      readOnly: false,
                                      decoration: InputDecoration(
                                        hintText: 'YYYY-MM',
                                        suffixIcon: IconButton(
                                          icon: const Icon(
                                            Icons.calendar_today,
                                          ),
                                          onPressed: () async {
                                            await selectTempDate(
                                              context,
                                              false,
                                            );
                                          },
                                        ),
                                      ),
                                      onChanged: (value) {
                                        setState(() {
                                          tempEndMonth = value;
                                        });
                                      },
                                      controller:
                                          TextEditingController(
                                              text: tempEndMonth,
                                            )
                                            ..selection =
                                                TextSelection.collapsed(
                                                  offset: tempEndMonth.length,
                                                ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16.0),

                    // 关联发电数据按钮
                    ElevatedButton(
                      onPressed: linkTempGenerationData,
                      child: const Text('关联发电数据'),
                    ),
                    const SizedBox(height: 16.0),

                    // 发电数据显示
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('总发电量(kWh):'),
                              TextFormField(
                                controller: tempTotalGenerationController,
                                readOnly: true,
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16.0),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('上网电量(kWh):'),
                              TextFormField(
                                controller: tempGridExportController,
                                readOnly: true,
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16.0),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('客户用电量(kWh):'),
                              TextFormField(
                                controller: tempCustomerUsageController,
                                readOnly: true,
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16.0),

                    // 电价信息
                    Text(
                      '电价信息:',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('客户电价(元/kWh):'),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: tempCustomerPriceController,
                                      readOnly: true,
                                      decoration: const InputDecoration(
                                        border: OutlineInputBorder(),
                                        labelText: '客户电价',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16.0),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('上网电价(元/kWh):'),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: tempGridPriceController,
                                      readOnly: true,
                                      decoration: const InputDecoration(
                                        border: OutlineInputBorder(),
                                        labelText: '上网电价',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16.0),

                    // 结算结果
                    Text(
                      '结算结果:',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('客户电费(元):'),
                              TextFormField(
                                controller: tempCustomerPaymentController,
                                readOnly: true,
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16.0),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('上网电费(元):'),
                              TextFormField(
                                controller: tempGridPaymentController,
                                readOnly: true,
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16.0),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('总电费(元):'),
                              TextFormField(
                                controller: tempTotalPaymentController,
                                readOnly: true,
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // 列间距
              const SizedBox(width: 24.0),

              // 右侧列 - 包含结算状态和备注
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '结算状态:',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8.0),

                    // 客户电费状态
                    Text('客户电费状态:'),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: SettlementStatus.values.map((status) {
                        return Row(
                          children: [
                            Radio<SettlementStatus>(
                              value: status,
                              groupValue: tempCustomerPaymentStatus,
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() {
                                    tempCustomerPaymentStatus = value;
                                  });
                                }
                              },
                            ),
                            Text(service.getStatusName(status)),
                          ],
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 16.0),

                    // 上网电费状态
                    Text('上网电费状态:'),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: SettlementStatus.values.map((status) {
                        return Row(
                          children: [
                            Radio<SettlementStatus>(
                              value: status,
                              groupValue: tempGridPaymentStatus,
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() {
                                    tempGridPaymentStatus = value;
                                  });
                                }
                              },
                            ),
                            Text(service.getStatusName(status)),
                          ],
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 24.0),

                    // 备注
                    Text('备注:'),
                    TextFormField(
                      controller: tempRemarkController,
                      maxLines: 6,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                    ),
                    // 操作按钮 - 保持在表单底部
                    const SizedBox(height: 24.0),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('取消'),
                        ),
                        const SizedBox(width: 8.0),
                        ElevatedButton(
                          onPressed: _submitForm,
                          child: const Text('保存'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// 结算记录卡片组件
// 1. 修改SettlementRecordCard组件，移除不必要的服务实例创建
class SettlementRecordCard extends StatelessWidget {
  final SettlementRecord record;
  final Function(SettlementRecord) onViewDetail;
  final Function(SettlementRecord) onEdit;
  final Function(SettlementRecord) onDelete;
  // 移除这一行: final SettlementRecordService service = SettlementRecordService();

  const SettlementRecordCard({
    super.key,
    required this.record,
    required this.onViewDetail,
    required this.onEdit,
    required this.onDelete,
  });

  // 添加静态方法或使用回调获取状态信息
  static Color getStatusColor(SettlementStatus status) {
    switch (status) {
      case SettlementStatus.pendingInvoice:
        return Colors.orange;
      case SettlementStatus.invoicedUnpaid:
        return Colors.blue;
      case SettlementStatus.invoicedPaid:
        return Colors.green;
    }
  }

  static String getStatusName(SettlementStatus status) {
    switch (status) {
      case SettlementStatus.pendingInvoice:
        return '待开票';
      case SettlementStatus.invoicedUnpaid:
        return '已开票未收款';
      case SettlementStatus.invoicedPaid:
        return '已开票已收款';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8.0),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            // 为每个内容项添加居中对齐
            Expanded(
              flex: 2,
              child: Text(
                '${record.startMonth} - ${record.endMonth}',
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center, // 添加居中对齐
              ),
            ),
            Expanded(
              flex: 1,
              child: Text(
                record.totalPayment.toStringAsFixed(2),
                textAlign: TextAlign.center, // 添加居中对齐
              ),
            ),
            Expanded(
              flex: 1,
              child: Text(
                record.customerPayment.toStringAsFixed(2),
                textAlign: TextAlign.center, // 添加居中对齐
              ),
            ),
            Expanded(
              flex: 1,
              child: Text(
                record.gridPayment.toStringAsFixed(2),
                textAlign: TextAlign.center, // 添加居中对齐
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(
                getStatusName(record.customerPaymentStatus),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: getStatusColor(record.customerPaymentStatus),
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(
                getStatusName(record.gridPaymentStatus),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: getStatusColor(record.gridPaymentStatus),
                ),
              ),
            ),
            // 操作列保持原来的居中布局
            Expanded(
              flex: 2,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center, // 保持居中
                children: [
                  // 按钮部分保持不变
                  IconButton(
                    icon: const Icon(Icons.info, color: Colors.blue),
                    onPressed: () => onViewDetail(record),
                    tooltip: '查看详情',
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.orange),
                    onPressed: () => onEdit(record),
                    tooltip: '修改',
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => onDelete(record),
                    tooltip: '删除',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 结算记录详情对话框
// 2. 修改SettlementDetailDialog组件，移除不必要的服务实例
class SettlementDetailDialog extends StatelessWidget {
  final SettlementRecord record;
  // 移除这一行: final SettlementRecordService service = SettlementRecordService();

  const SettlementDetailDialog({super.key, required this.record});

  @override
  Widget build(BuildContext context) {
    // 创建日期格式化对象
    final dateFormat = DateFormat('yyyy-MM-dd HH:mm:ss');

    return AlertDialog(
      title: const Text('结算记录详情'),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDetailRow(
              '结算年月区间',
              '${record.startMonth} - ${record.endMonth}',
            ),
            _buildDetailRow(
              '总发电量',
              '${record.totalGeneration.toStringAsFixed(2)} kWh',
            ),
            _buildDetailRow(
              '客户用电量',
              '${record.customerUsage.toStringAsFixed(2)} kWh',
            ),
            _buildDetailRow(
              '上网电量',
              '${record.gridExport.toStringAsFixed(2)} kWh',
            ),
            _buildDetailRow(
              '客户电价',
              '${record.customerPrice.toStringAsFixed(4)} 元/度',
            ),
            _buildDetailRow(
              '上网电价',
              '${record.gridPrice.toStringAsFixed(4)} 元/度',
            ),
            _buildDetailRow(
              '客户电费',
              '${record.customerPayment.toStringAsFixed(2)} 元',
            ),
            _buildDetailRow(
              '上网电费',
              '${record.gridPayment.toStringAsFixed(2)} 元',
            ),
            _buildDetailRow(
              '总电费',
              '${record.totalPayment.toStringAsFixed(2)} 元',
            ),
            _buildDetailRow(
              '客户电费状态',
              SettlementRecordCard.getStatusName(record.customerPaymentStatus),
            ),
            _buildDetailRow(
              '上网电费状态',
              SettlementRecordCard.getStatusName(record.gridPaymentStatus),
            ),
            _buildDetailRow('备注', record.remark ?? '无'),
            // 添加创建时间和修改时间
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '创建时间:',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    dateFormat.format(record.createdAt),
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '修改时间:',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    record.lastModifiedAt != null
                        ? dateFormat.format(record.lastModifiedAt!)
                        : '无',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('关闭'),
        ),
      ],
    );
  }

  // 构建详情行
  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

// 删除确认对话框
class DeleteConfirmationDialog extends StatelessWidget {
  final SettlementRecord record;
  final Future<void> Function(SettlementRecord) onConfirm;

  const DeleteConfirmationDialog({
    super.key,
    required this.record,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('确认删除'),
      content: Text(
        '确定要删除 ${record.startMonth} - ${record.endMonth} 的结算记录吗？\n\n注意：删除后可以通过回收站恢复。',
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('取消'),
        ),
        ElevatedButton(
          onPressed: () async {
            // 先关闭对话框，再执行异步操作
            Navigator.of(context).pop();
            // 执行删除操作
            await onConfirm(record);
          },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          child: const Text('删除'),
        ),
      ],
    );
  }
}
