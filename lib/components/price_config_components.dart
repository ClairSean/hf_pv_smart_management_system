import 'package:flutter/material.dart';
import 'package:hf_pv_smart_management_system/models/price_config_data.dart';
import 'package:intl/intl.dart';

class PriceConfigFormDialog extends StatefulWidget {
  final ElectricityPriceConfig? config; // 为null时表示新建，否则表示编辑
  final String stationId;
  final Function(ElectricityPriceConfig) onCheckConflict;
  final bool isEdit; // 标记是否为编辑模式

  const PriceConfigFormDialog({
    super.key,
    this.config,
    required this.stationId,
    required this.onCheckConflict,
    required this.isEdit,
  });

  @override
  State<PriceConfigFormDialog> createState() => _PriceConfigFormDialogState();
}

class _PriceConfigFormDialogState extends State<PriceConfigFormDialog> {
  late PriceType _selectedPriceType;
  late TextEditingController _startMonthController;
  late TextEditingController _endMonthController;
  late TextEditingController _priceController;
  late TextEditingController _remarkController;

  @override
  void initState() {
    super.initState();

    // 根据是否为编辑模式初始化控制器
    if (widget.config != null) {
      _selectedPriceType = widget.config!.priceType;
      _startMonthController = TextEditingController(
        text: widget.config!.startMonth,
      );
      _endMonthController = TextEditingController(
        text: widget.config!.endMonth,
      );
      _priceController = TextEditingController(
        text: widget.config!.price.toString(),
      );
      _remarkController = TextEditingController(
        text: widget.config!.remark ?? '',
      );
    } else {
      _selectedPriceType = PriceType.customer;
      _startMonthController = TextEditingController();
      _endMonthController = TextEditingController();
      _priceController = TextEditingController();
      _remarkController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _startMonthController.dispose();
    _endMonthController.dispose();
    _priceController.dispose();
    _remarkController.dispose();
    super.dispose();
  }

  // 选择日期的方法
  Future<void> selectDate(BuildContext context, bool isStart) async {
    final now = DateTime.now();
    // 解析当前值作为初始日期
    DateTime initialDate = now;

    if (isStart && _startMonthController.text.isNotEmpty) {
      try {
        initialDate = DateTime.parse('${_startMonthController.text}-01');
      } catch (_) {}
    } else if (!isStart && _endMonthController.text.isNotEmpty) {
      try {
        initialDate = DateTime.parse('${_endMonthController.text}-01');
      } catch (_) {}
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
      initialEntryMode: DatePickerEntryMode.calendar,
      locale: const Locale('zh', 'CN'),
    );

    if (picked != null) {
      final formattedDate = DateFormat('yyyy-MM').format(picked);
      setState(() {
        if (isStart) {
          _startMonthController.text = formattedDate;
        } else {
          _endMonthController.text = formattedDate;
        }
      });
    }
  }

  // 验证表单并返回配置对象
  ElectricityPriceConfig? _validateAndGetConfig() {
    // 验证必填项
    if (_startMonthController.text.isEmpty ||
        _endMonthController.text.isEmpty ||
        _priceController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('请填写所有必填项')));
      return null;
    }

    // 验证价格格式
    final price = double.tryParse(_priceController.text);
    if (price == null || price < 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('请输入有效的价格')));
      return null;
    }

    // 创建配置对象
    final config = ElectricityPriceConfig(
      stationId: widget.stationId,
      priceType: _selectedPriceType,
      startMonth: _startMonthController.text,
      endMonth: _endMonthController.text,
      price: price,
      remark: _remarkController.text.isEmpty ? null : _remarkController.text,
    );

    // 验证日期区间
    if (!config.isValidDateRange()) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('日期区间无效，请检查格式和逻辑')));
      return null;
    }

    // 验证价格格式
    if (!config.isValidPrice()) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('价格需保留4位小数')));
      return null;
    }

    // 检查冲突
    if (widget.onCheckConflict(config)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('存在时间冲突的电价配置')));
      return null;
    }

    return config;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.isEdit ? '编辑电价配置' : '新建电价配置'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 电价类型
            DropdownButtonFormField<PriceType>(
              value: _selectedPriceType,
              decoration: const InputDecoration(labelText: '电价类型'),
              items: [
                DropdownMenuItem(
                  value: PriceType.customer,
                  child: const Text('客户电价（自用）'),
                ),
                DropdownMenuItem(
                  value: PriceType.grid,
                  child: const Text('上网电价（售电给电网）'),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedPriceType = value!;
                });
              },
            ),
            const SizedBox(height: 12),

            // 生效开始年月
            TextFormField(
              controller: _startMonthController,
              decoration: InputDecoration(
                labelText: '生效开始年月',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: () => selectDate(context, true),
                ),
              ),
              readOnly: true,
            ),
            const SizedBox(height: 12),

            // 生效结束年月
            TextFormField(
              controller: _endMonthController,
              decoration: InputDecoration(
                labelText: '生效结束年月',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: () => selectDate(context, false),
                ),
              ),
              readOnly: true,
            ),
            const SizedBox(height: 12),

            // 单价
            TextFormField(
              controller: _priceController,
              decoration: const InputDecoration(
                labelText: '单价（元/度）',
                suffixText: '元/度',
              ),
              keyboardType: TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 12),

            // 备注
            TextFormField(
              controller: _remarkController,
              decoration: const InputDecoration(labelText: '备注（可选）'),
              maxLines: 2,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('取消'),
        ),
        ElevatedButton(
          onPressed: () {
            final config = _validateAndGetConfig();
            if (config != null) {
              Navigator.of(context).pop(config);
            }
          },
          child: const Text('保存'),
        ),
      ],
    );
  }
}
