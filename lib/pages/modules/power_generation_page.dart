import 'dart:io';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:hf_pv_smart_management_system/models/power_station_data.dart';
import 'package:hf_pv_smart_management_system/models/power_generation_data.dart';
import 'package:hf_pv_smart_management_system/services/power_generation_service.dart';
import 'package:hf_pv_smart_management_system/components/power_generation_components.dart';

class PowerGenerationPage extends StatefulWidget {
  final PowerStation selectedStation;

  const PowerGenerationPage({super.key, required this.selectedStation});

  @override
  State<PowerGenerationPage> createState() => _PowerGenerationPageState();
}

class _PowerGenerationPageState extends State<PowerGenerationPage> {
  final PowerGenerationService _service = PowerGenerationService();
  List<PowerGenerationData> _generationDataList = [];
  bool _isLoading = true;

  // 年份选择相关状态
  String? _selectedYear;
  List<String> _availableYears = [];
  List<PowerGenerationData> _filteredDataList = [];

  // 表单控制
  final _formKey = GlobalKey<FormState>();
  final _yearMonthController = TextEditingController();
  final _totalGenerationController = TextEditingController();
  final _gridExportController = TextEditingController();
  final _customerUsageController = TextEditingController();
  final _remarkController = TextEditingController();

  // 用于跟踪当前悬停的月份索引
  int? _hoveredIndex;
  // 用于控制自定义提示框的显示位置
  Offset _tooltipPosition = Offset.zero;

  @override
  void initState() {
    super.initState();
    _initHive();
  }

  @override
  void didUpdateWidget(PowerGenerationPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedStation.id != widget.selectedStation.id) {
      // 修改：使用id字段代替key
      _initHive();
    }
  }

  Future<void> _initHive() async {
    await _service.initHive();
    _loadGenerationData();
    _filterDataByYear(_selectedYear ?? '');
  }

  // 加载发电数据
  void _loadGenerationData() {
    setState(() {
      _generationDataList = _service.loadGenerationData(
        widget.selectedStation.id, // 修改：使用id字段代替key
      );

      // 提取所有可用年份
      _availableYears = _service.extractAvailableYears(_generationDataList);

      // 检查选中的年份是否仍然有效
      if (_selectedYear != null && !_availableYears.contains(_selectedYear)) {
        _selectedYear = _availableYears.isNotEmpty
            ? _availableYears.first
            : null;
      }

      // 默认选择最近的年份
      if (_availableYears.isNotEmpty && _selectedYear == null) {
        _selectedYear = _availableYears.first;
        _filterDataByYear(_selectedYear!);
      } else if (_selectedYear != null) {
        _filterDataByYear(_selectedYear!);
      }

      _isLoading = false;
    });
  }

  // 根据选择的年份筛选数据
  void _filterDataByYear(String year) {
    setState(() {
      _selectedYear = year;
      _filteredDataList = _service.filterDataByYear(
        _generationDataList,
        year,
        widget.selectedStation.id, // 修改：使用id字段代替key
      );
    });
  }

  // 保存发电数据
  Future<void> _saveGenerationData() async {
    final newData = PowerGenerationData(
      stationId: widget.selectedStation.id, // 修改：使用id字段代替key
      yearMonth: _yearMonthController.text,
      totalGeneration: double.tryParse(_totalGenerationController.text) ?? 0.0,
      gridExport: double.tryParse(_gridExportController.text) ?? 0.0,
      customerUsage: double.tryParse(_customerUsageController.text) ?? 0.0,
      remark: _remarkController.text,
    );

    // 验证年月格式
    if (!newData.isValidYearMonth()) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('年月格式无效，请使用yyyy-MM格式')));
      return;
    }

    // 验证数据合理性
    if (!newData.isValidData()) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('电量数据不合理，请检查输入')));
      return;
    }

    // 检查是否存在相同年月的数据
    if (_service.hasConflict(newData, _generationDataList)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('该年月的数据已存在，请重新选择')));
      return;
    }

    // 在异步操作前获取ScaffoldMessenger引用
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    // 保存到Hive
    await _service.saveGenerationData(newData);
    _loadGenerationData();
    _resetForm();

    // 使用预先获取的scaffoldMessenger显示SnackBar
    scaffoldMessenger.showSnackBar(const SnackBar(content: Text('发电数据保存成功')));
  }

  // 编辑发电数据
  Future<void> _editGenerationData(PowerGenerationData data) async {
    // 创建临时控制器用于弹窗表单
    final tempYearMonthController = TextEditingController(text: data.yearMonth);
    final tempTotalGenerationController = TextEditingController(
      text: data.totalGeneration.toString(),
    );
    final tempGridExportController = TextEditingController(
      text: data.gridExport.toString(),
    );
    final tempCustomerUsageController = TextEditingController(
      text: data.customerUsage.toString(),
    );
    final tempRemarkController = TextEditingController(text: data.remark ?? '');
    final tempFormKey = GlobalKey<FormState>();

    // 选择年月的方法（用于弹窗内）
    Future<void> selectDateInDialog(BuildContext context) async {
      final now = DateTime.now();
      DateTime initialDate = now;
      if (tempYearMonthController.text.isNotEmpty) {
        try {
          initialDate = DateTime.parse('${tempYearMonthController.text}-01');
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
        tempYearMonthController.text = formattedDate;
      }
    }

    // 显示编辑弹窗
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('编辑发电数据'),
          content: PowerGenerationForm(
            formKey: tempFormKey,
            yearMonthController: tempYearMonthController,
            totalGenerationController: tempTotalGenerationController,
            gridExportController: tempGridExportController,
            customerUsageController: tempCustomerUsageController,
            remarkController: tempRemarkController,
            onSelectDate: selectDateInDialog,
            isEdit: true,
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
                if (tempFormKey.currentState!.validate()) {
                  // 判断是否输入了客户用电量
                  final bool hasCustomerUsage =
                      tempCustomerUsageController.text.isNotEmpty;

                  // 创建编辑后的数据对象进行验证
                  final editedData = PowerGenerationData(
                    stationId: widget.selectedStation.id, // 修改：使用id字段代替key
                    yearMonth: tempYearMonthController.text,
                    totalGeneration: double.parse(
                      tempTotalGenerationController.text,
                    ),
                    gridExport: double.parse(tempGridExportController.text),
                    customerUsage: hasCustomerUsage
                        ? double.parse(tempCustomerUsageController.text)
                        : double.parse(tempTotalGenerationController.text) -
                              double.parse(tempGridExportController.text),
                    remark: tempRemarkController.text.isEmpty
                        ? null
                        : tempRemarkController.text,
                  );

                  // 验证数据
                  if (!editedData.isValidYearMonth()) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('年月格式无效，请使用yyyy-MM格式')),
                    );
                    return;
                  }

                  if (!editedData.isValidData()) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('电量数据不合理，请检查输入')),
                    );
                    return;
                  }

                  // 检查冲突（排除自身）
                  if (_service.checkEditConflict(
                    editedData,
                    _generationDataList,
                    data.key,
                  )) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('该年月的数据已存在，请重新选择')),
                    );
                    return;
                  }

                  // 更新数据
                  data.updateData(
                    yearMonth: editedData.yearMonth,
                    totalGeneration: editedData.totalGeneration,
                    gridExport: editedData.gridExport,
                    customerUsage: editedData.customerUsage,
                    remark: editedData.remark,
                  );

                  // 在异步操作前获取必要的对象引用
                  final navigatorState = Navigator.of(context);
                  final scaffoldMessenger = ScaffoldMessenger.of(context);

                  // 保存到Hive
                  await data.save();

                  // 使用预先获取的navigatorState关闭弹窗
                  navigatorState.pop();

                  // 重新加载数据
                  _loadGenerationData();

                  // 使用预先获取的scaffoldMessenger显示成功提示
                  scaffoldMessenger.showSnackBar(
                    const SnackBar(content: Text('发电数据更新成功')),
                  );
                }
              },
              child: const Text('保存'),
            ),
          ],
        );
      },
    );
  }

  // 删除发电数据
  Future<void> _deleteGenerationData(dynamic id) async {
    // 在异步操作前获取ScaffoldMessenger引用
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    await _service.deleteGenerationData(id);
    _loadGenerationData();

    // 使用预先获取的scaffoldMessenger显示SnackBar
    scaffoldMessenger.showSnackBar(const SnackBar(content: Text('发电数据已删除')));
  }

  // 重置表单
  void _resetForm() {
    _formKey.currentState?.reset();
    _yearMonthController.clear();
    _totalGenerationController.clear();
    _gridExportController.clear();
    _customerUsageController.clear();
    _remarkController.clear();
  }

  // 选择年月
  Future<void> _selectYearMonth(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
      initialEntryMode: DatePickerEntryMode.calendar,
      locale: const Locale('zh', 'CN'),
    );

    if (picked != null) {
      final formattedDate = DateFormat('yyyy-MM').format(picked);
      _yearMonthController.text = formattedDate;
    }
  }

  // 显示新建发电数据弹窗
  void _showNewGenerationDataDialog() {
    // 重置表单
    _resetForm();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('新建发电数据'),
          content: PowerGenerationForm(
            formKey: _formKey,
            yearMonthController: _yearMonthController,
            totalGenerationController: _totalGenerationController,
            gridExportController: _gridExportController,
            customerUsageController: _customerUsageController,
            remarkController: _remarkController,
            onSelectDate: _selectYearMonth,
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
                if (_formKey.currentState!.validate()) {
                  // 关闭弹窗
                  Navigator.of(context).pop();
                  // 保存发电数据
                  await _saveGenerationData();
                }
              },
              child: const Text('保存'),
            ),
          ],
        );
      },
    );
  }

  // 删除确认对话框
  void _showDeleteConfirmation(int dataKey) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: const Text('确定要删除这条发电数据吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteGenerationData(dataKey);
            },
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }

  // 图表触摸回调
  void _onChartTouch(FlTouchEvent event, BarTouchResponse? barTouchResponse) {
    if (barTouchResponse != null && barTouchResponse.spot != null) {
      final spot = barTouchResponse.spot!;
      final groupIndex = spot.touchedBarGroupIndex;

      final localPosition = event.localPosition;
      setState(() {
        _hoveredIndex = groupIndex;
        if (localPosition != null) {
          _tooltipPosition = Offset(
            localPosition.dx - 125, // 居中显示提示框
            localPosition.dy - 180, // 显示在鼠标上方
          );
        }
      });
    }
  }

  // 隐藏提示框
  void _hideTooltip() {
    setState(() {
      _hoveredIndex = null;
    });
  }

  // 选择保存路径
  Future<String?> _selectSavePath(
    String extension,
    String suggestedName,
  ) async {
    try {
      final directory = await getDownloadsDirectory();
      final result = await FilePicker.platform.saveFile(
        dialogTitle: '选择保存路径',
        fileName: suggestedName,
        initialDirectory: directory?.path,
        type: FileType.custom,
        allowedExtensions: [extension],
      );
      return result;
    } catch (e) {
      return null;
    }
  }

  // 选择文件
  Future<File?> _selectFile(String extension) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        dialogTitle: '选择文件',
        type: FileType.custom,
        allowedExtensions: [extension],
        allowMultiple: false,
      );
      if (result != null && result.files.single.path != null) {
        return File(result.files.single.path!);
      }
    } catch (e) {
      // 忽略错误
    }
    return null;
  }

  // 下载模板
  Future<void> _downloadTemplate() async {
    final savePath = await _selectSavePath(
      'xlsx',
      '发电数据模板_${DateTime.now().toString().substring(0, 10)}.xlsx',
    );
    if (savePath != null) {
      try {
        await _service.downloadTemplate(savePath);
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('模板下载成功：$savePath')));
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('模板下载失败：$e')));
        }
      }
    }
  }

  // 导入数据
  Future<void> _importData() async {
    final file = await _selectFile('xlsx');
    if (file != null) {
      try {
        final importedCount = await _service.importGenerationData(file);
        _loadGenerationData();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('导入成功，共导入 $importedCount 条数据')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('导入失败：$e')));
        }
      }
    }
  }

  // 导出当前电站发电数据
  Future<void> _exportCurrentStationData() async {
    final savePath = await _selectSavePath(
      'xlsx',
      '${widget.selectedStation.name}_发电数据导出_${DateTime.now().toString().substring(0, 10)}.xlsx',
    );
    if (savePath != null) {
      try {
        final resultPath = await _service.exportStationGenerationData(
          widget.selectedStation.id,
          savePath,
        );
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('导出成功：$resultPath')));
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('导出失败：$e')));
        }
      }
    }
  }

  // 导出全部发电数据
  Future<void> _exportAllData() async {
    final savePath = await _selectSavePath(
      'xlsx',
      '全部发电数据导出_${DateTime.now().toString().substring(0, 10)}.xlsx',
    );
    if (savePath != null) {
      try {
        final resultPath = await _service.exportAllGenerationData(savePath);
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('导出成功：$resultPath')));
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('导出失败：$e')));
        }
      }
    }
  }

  @override
  void dispose() {
    _yearMonthController.dispose();
    _totalGenerationController.dispose();
    _gridExportController.dispose();
    _customerUsageController.dispose();
    _remarkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double maxValue = _service.getMaxValue(_filteredDataList);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '发电数据管理 - ${widget.selectedStation.name}',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        actions: [
          // 下载模板按钮
          IconButton(
            tooltip: '下载模板',
            icon: const Icon(Icons.file_download),
            onPressed: _downloadTemplate,
          ),

          // 导入按钮
          IconButton(
            tooltip: '导入数据',
            icon: const Icon(Icons.file_upload),
            onPressed: _importData,
          ),

          // 导出按钮 - 使用下拉菜单提供两种导出选项
          PopupMenuButton(
            tooltip: '导出数据',
            icon: const Icon(Icons.save_alt),
            itemBuilder: (context) => [
              PopupMenuItem(
                onTap: _exportCurrentStationData,
                child: const Text('导出当前电站发电数据'),
              ),
              PopupMenuItem(
                onTap: _exportAllData,
                child: const Text('导出全部发电数据'),
              ),
            ],
          ),

          const SizedBox(width: 8),

          ElevatedButton(
            onPressed: _showNewGenerationDataDialog,
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.white,
              textStyle: const TextStyle(fontSize: 14),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            child: const Text('新建发电数据'),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 年份选择下拉框
                  if (_availableYears.isNotEmpty) ...[
                    DropdownButtonFormField<String>(
                      value: _selectedYear,
                      decoration: const InputDecoration(
                        labelText: '选择年份',
                        border: OutlineInputBorder(),
                      ),
                      items: _availableYears.map((year) {
                        return DropdownMenuItem(
                          value: year,
                          child: Text('$year年'),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          _filterDataByYear(value);
                        }
                      },
                    ),
                    const SizedBox(height: 20),
                  ],
                  // 柱状图
                  PowerGenerationChart(
                    filteredDataList: _filteredDataList,
                    hoveredIndex: _hoveredIndex,
                    tooltipPosition: _tooltipPosition,
                    touchCallback: _onChartTouch,
                    onExit: _hideTooltip,
                    onEditData: (data) {
                      _hideTooltip();
                      _editGenerationData(data);
                    },
                    onDeleteData: (dataKey) {
                      _hideTooltip();
                      _showDeleteConfirmation(dataKey);
                    },
                    maxValue: maxValue,
                  ),
                ],
              ),
            ),
    );
  }
}
