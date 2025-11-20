import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:hf_pv_smart_management_system/models/power_station_data.dart';
import 'package:hf_pv_smart_management_system/models/settlement_record_data.dart';
import 'package:hf_pv_smart_management_system/services/settlement_record_service.dart';
import 'package:hf_pv_smart_management_system/components/settlement_record_components.dart';

class SettlementRecordPage extends StatefulWidget {
  final PowerStation selectedStation;

  const SettlementRecordPage({super.key, required this.selectedStation});

  @override
  State<SettlementRecordPage> createState() => _SettlementRecordPageState();
}

class _SettlementRecordPageState extends State<SettlementRecordPage> {
  // 服务引用
  final SettlementRecordService _service = SettlementRecordService();

  // 状态变量
  List<SettlementRecord> _settlementRecords = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initService();
  }

  Future<void> _initService() async {
    await _service.init();
    _loadData();
  }

  // 修改 _loadData 方法中的电站ID获取方式
  void _loadData() {
    setState(() {
      // 加载结算记录 - 将key.toString()改为id
      _settlementRecords = _service.loadSettlementRecords(
        widget.selectedStation.id,
      );
      _isLoading = false;
    });
  }

  // 修改 _showNewSettlementDialog 方法中的发电数据和电价配置加载
  void _showNewSettlementDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('新建结算记录'),
              content: SingleChildScrollView(
                child: SettlementRecordForm(
                  selectedStation: widget.selectedStation,
                  generationDataList: _service.loadGenerationData(
                    widget.selectedStation.id, // 修改这里
                  ),
                  priceConfigs: _service.loadPriceConfigs(
                    widget.selectedStation.id, // 修改这里
                  ),
                  onSubmit: (newRecord) async {
                    // 检查是否存在时间冲突的结算记录
                    if (_service.hasConflict(_settlementRecords, newRecord)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('存在时间冲突的结算记录，请重新选择周期')),
                      );
                      return;
                    }

                    // 在异步操作前获取必要的对象引用
                    final navigatorState = Navigator.of(context);
                    final scaffoldMessenger = ScaffoldMessenger.of(
                      this.context,
                    );

                    // 保存到Hive
                    await _service.saveNewRecord(newRecord);
                    navigatorState.pop(); // 使用预先获取的navigatorState
                    _loadData();

                    // 使用预先获取的scaffoldMessenger显示SnackBar
                    scaffoldMessenger.showSnackBar(
                      const SnackBar(content: Text('结算记录保存成功')),
                    );
                  },
                  hasConflict: (newRecord) {
                    return _service.hasConflict(_settlementRecords, newRecord);
                  },
                ),
              ),
              actions: [], // 操作按钮已在表单组件中实现
            );
          },
        );
      },
    );
  }

  // 修改 _showEditSettlementDialog 方法中的发电数据和电价配置加载
  void _showEditSettlementDialog(SettlementRecord record) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('修改结算记录'),
              content: SingleChildScrollView(
                child: SettlementRecordForm(
                  selectedStation: widget.selectedStation,
                  generationDataList: _service.loadGenerationData(
                    widget.selectedStation.id, // 修改这里
                  ),
                  priceConfigs: _service.loadPriceConfigs(
                    widget.selectedStation.id, // 修改这里
                  ),
                  record: record,
                  onSubmit: (updatedRecord) async {
                    // 检查是否存在时间冲突（排除当前记录）
                    if (_service.hasConflict(
                      _settlementRecords,
                      updatedRecord,
                      excludeId: record.key,
                    )) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('存在时间冲突的结算记录，请重新选择周期')),
                      );
                      return;
                    }

                    // 更新记录属性
                    record.stationId = updatedRecord.stationId;
                    record.startMonth = updatedRecord.startMonth;
                    record.endMonth = updatedRecord.endMonth;
                    record.totalGeneration = updatedRecord.totalGeneration;
                    record.customerUsage = updatedRecord.customerUsage;
                    record.gridExport = updatedRecord.gridExport;
                    record.customerPrice = updatedRecord.customerPrice;
                    record.gridPrice = updatedRecord.gridPrice;
                    record.customerPayment = updatedRecord.customerPayment;
                    record.gridPayment = updatedRecord.gridPayment;
                    record.totalPayment = updatedRecord.totalPayment;
                    record.customerPaymentStatus =
                        updatedRecord.customerPaymentStatus;
                    record.gridPaymentStatus = updatedRecord.gridPaymentStatus;
                    record.remark = updatedRecord.remark;

                    // 在异步操作前获取必要的对象引用
                    final navigatorState = Navigator.of(context);
                    final scaffoldMessenger = ScaffoldMessenger.of(
                      this.context,
                    );

                    // 保存更改
                    await _service.updateRecord(record);
                    navigatorState.pop(); // 使用预先获取的navigatorState
                    _loadData();

                    // 使用预先获取的scaffoldMessenger显示SnackBar
                    scaffoldMessenger.showSnackBar(
                      const SnackBar(content: Text('结算记录更新成功')),
                    );
                  },
                  hasConflict: (updatedRecord) {
                    return _service.hasConflict(
                      _settlementRecords,
                      updatedRecord,
                      excludeId: record.key,
                    );
                  },
                ),
              ),
              actions: [], // 操作按钮已在表单组件中实现
            );
          },
        );
      },
    );
  }

  // 查看结算记录详情
  void _showSettlementDetailDialog(SettlementRecord record) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return SettlementDetailDialog(record: record);
      },
    );
  }

  // 显示删除确认弹窗
  // 修复_showDeleteConfirmDialog方法
  void _showDeleteConfirmDialog(SettlementRecord record) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return DeleteConfirmationDialog(
          record: record,
          onConfirm: (record) async {
            // 关闭对话框
            Navigator.of(dialogContext).pop();

            try {
              // 执行软删除
              await _service.deleteRecord(record);
              // 刷新数据
              _loadData();

              // 使用State的context和mounted检查
              if (mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('结算记录删除成功')));
              }
            } catch (e) {
              // 使用State的context和mounted检查
              if (mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('删除失败: $e')));
              }
            }
          },
        );
      },
    );
  }

  // 下载模板
  // 在类中添加选择保存路径和选择文件的方法
  // 选择保存路径
  Future<String?> _selectSavePath(
    String extension, [
    String? suggestedName,
  ]) async {
    try {
      final directory = await getDownloadsDirectory();
      final result = await FilePicker.platform.saveFile(
        dialogTitle: '选择保存路径',
        fileName:
            suggestedName ??
            'settlement_record_${DateTime.now().toString().substring(0, 10)}.$extension',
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

  // 修复_downloadTemplate方法
  Future<void> _downloadTemplate() async {
    try {
      final savePath = await _selectSavePath(
        'xlsx',
        '结算记录导入导出模板_${DateTime.now().toString().substring(0, 10)}.xlsx',
      );
      if (savePath != null) {
        await _service.downloadTemplate(savePath);
        // 添加mounted检查
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('模板下载成功：$savePath')));
        }
      }
    } catch (e) {
      // 添加mounted检查
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('模板下载失败：$e')));
      }
    }
  }

  // 修复_importData方法
  Future<void> _importData() async {
    try {
      final file = await _selectFile('xlsx');
      if (file != null) {
        final resultData = await _service.importSettlementRecords(file);

        // 添加mounted检查
        if (mounted) {
          if (resultData['success']) {
            _loadData();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  '导入完成:\n成功导入: ${resultData['importedCount']}条\n冲突跳过: ${resultData['conflictCount']}条\n无效数据: ${resultData['invalidCount']}条',
                ),
                duration: Duration(seconds: 3),
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('导入失败: ${resultData['error']}')),
            );
          }
        }
      }
    } catch (e) {
      // 添加mounted检查
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('导入失败: $e')));
      }
    }
  }

  // 修复_exportStationData方法
  Future<void> _exportStationData() async {
    try {
      final savePath = await _selectSavePath(
        'xlsx',
        '${widget.selectedStation.name}_结算记录_${DateTime.now().toString().substring(0, 10)}.xlsx',
      );
      if (savePath != null) {
        await _service.exportStationSettlementRecords(
          widget.selectedStation.id,
          savePath,
        );
        // 添加mounted检查
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('导出成功：$savePath')));
        }
      }
    } catch (e) {
      // 添加mounted检查
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('导出失败: $e')));
      }
    }
  }

  // 修复_exportAllData方法
  Future<void> _exportAllData() async {
    try {
      final savePath = await _selectSavePath(
        'xlsx',
        '全部结算记录_${DateTime.now().toString().substring(0, 10)}.xlsx',
      );
      if (savePath != null) {
        await _service.exportAllSettlementRecords(savePath);
        // 添加mounted检查
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('导出成功：$savePath')));
        }
      }
    } catch (e) {
      // 添加mounted检查
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('导出失败: $e')));
      }
    }
  }

  // 修改AppBar中的按钮布局
  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '结算登记 - ${widget.selectedStation.name}',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        actions: [
          // 下载模板按钮
          IconButton(
            tooltip: '下载XLSX模板',
            icon: const Icon(Icons.file_download),
            onPressed: _downloadTemplate,
          ),
          const SizedBox(width: 8),

          // 导入按钮
          IconButton(
            tooltip: '导入XLSX数据',
            icon: const Icon(Icons.file_upload),
            onPressed: _importData,
          ),
          const SizedBox(width: 8),

          // 导出按钮 - 显示导出菜单
          IconButton(
            tooltip: '导出数据',
            icon: const Icon(Icons.save_alt),
            onPressed: _showExportMenu,
          ),
          const SizedBox(width: 8.0),

          // 新建按钮
          ElevatedButton(
            onPressed: _showNewSettlementDialog,
            child: const Text('新建结算记录'),
          ),
          const SizedBox(width: 16.0),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 结算记录列表
              if (_settlementRecords.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 40.0),
                    child: Text('暂无结算记录'),
                  ),
                )
              else
                // 列表头部
                Container(
                  padding: const EdgeInsets.all(12.0),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  child: Row(
                    children: [
                      // 为每个表头项添加居中对齐
                      Expanded(
                        flex: 2,
                        child: const Text(
                          '结算年月区间',
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: const Text(
                          '总电费(元)',
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: const Text(
                          '客户电费(元)',
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: const Text(
                          '上网电费(元)',
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: const Text(
                          '客户电费状态',
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: const Text(
                          '上网电费状态',
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: const Text('操作', textAlign: TextAlign.center),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 8.0),

              // 列表内容
              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: _settlementRecords.length,
                itemBuilder: (context, index) {
                  final record = _settlementRecords[index];
                  return SettlementRecordCard(
                    record: record,
                    onViewDetail: _showSettlementDetailDialog,
                    onEdit: _showEditSettlementDialog,
                    onDelete: _showDeleteConfirmDialog,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 添加单独的导出菜单方法
  void _showExportMenu() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.file_copy),
                title: Text('导出当前电站数据'),
                onTap: () {
                  Navigator.pop(context);
                  _exportStationData();
                },
              ),
              ListTile(
                leading: Icon(Icons.file_copy),
                title: Text('导出全部数据'),
                onTap: () {
                  Navigator.pop(context);
                  _exportAllData();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void didUpdateWidget(covariant SettlementRecordPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedStation.id != oldWidget.selectedStation.id) {
      // 修改这里
      _loadData();
    }
  }
}
