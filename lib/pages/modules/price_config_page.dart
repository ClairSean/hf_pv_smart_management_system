import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:hf_pv_smart_management_system/models/power_station_data.dart';
import 'package:hf_pv_smart_management_system/models/price_config_data.dart';
import 'package:hf_pv_smart_management_system/components/price_config_components.dart';
import 'package:hf_pv_smart_management_system/services/price_config_service.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';

class ElectricityPriceConfigPage extends StatefulWidget {
  final PowerStation selectedStation;

  const ElectricityPriceConfigPage({super.key, required this.selectedStation});

  @override
  State<ElectricityPriceConfigPage> createState() =>
      _ElectricityPriceConfigPageState();
}

class _ElectricityPriceConfigPageState
    extends State<ElectricityPriceConfigPage> {
  final ElectricityPriceService _service = ElectricityPriceService();
  List<ElectricityPriceConfig> _priceConfigs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await _service.init();
    _loadPriceConfigs();
  }

  void _loadPriceConfigs() {
    setState(() {
      _priceConfigs = _service.getPriceConfigs(
        widget.selectedStation.id, // 修改：使用id字段代替key
      );
      _isLoading = false;
    });
  }

  // 显示新建电价配置弹窗
  void _showNewPriceConfigDialog() async {
    // 在第一个异步操作前获取ScaffoldMessenger
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    final result = await showDialog<ElectricityPriceConfig>(
      context: context,
      builder: (BuildContext context) {
        return PriceConfigFormDialog(
          stationId: widget.selectedStation.id, // 修改：使用id字段代替key
          onCheckConflict: (config) =>
              _service.hasConflict(config, _priceConfigs, null),
          isEdit: false,
        );
      },
    );

    if (result != null) {
      await _service.addPriceConfig(result);
      _loadPriceConfigs();
      scaffoldMessenger.showSnackBar(const SnackBar(content: Text('电价配置保存成功')));
    }
  }

  // 显示编辑电价配置弹窗
  void _showEditPriceConfigDialog(ElectricityPriceConfig config) async {
    // 在第一个异步操作前获取ScaffoldMessenger
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    final result = await showDialog<ElectricityPriceConfig>(
      context: context,
      builder: (BuildContext context) {
        return PriceConfigFormDialog(
          config: config,
          stationId: widget.selectedStation.id, // 修改：使用id字段代替key
          onCheckConflict: (editedConfig) =>
              _service.hasConflict(editedConfig, _priceConfigs, config.key),
          isEdit: true,
        );
      },
    );

    if (result != null) {
      // 更新原始配置对象
      config.priceType = result.priceType;
      config.startMonth = result.startMonth;
      config.endMonth = result.endMonth;
      config.price = result.price;
      config.remark = result.remark;

      await _service.updatePriceConfig(config);
      _loadPriceConfigs();
      scaffoldMessenger.showSnackBar(const SnackBar(content: Text('电价配置更新成功')));
    }
  }

  @override
  void didUpdateWidget(covariant ElectricityPriceConfigPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 检查选中的电站id是否发生变化
    if (widget.selectedStation.id != oldWidget.selectedStation.id) {
      // 修改：使用id字段代替key
      _loadPriceConfigs();
    }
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
      '电价配置模板_${DateTime.now().toString().substring(0, 10)}.xlsx',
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
        final importedCount = await _service.importPriceConfigs(file);
        _loadPriceConfigs();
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

  // 导出当前电站电价配置
  Future<void> _exportCurrentStationData() async {
    final savePath = await _selectSavePath(
      'xlsx',
      '${widget.selectedStation.name}_电价配置导出_${DateTime.now().toString().substring(0, 10)}.xlsx',
    );
    if (savePath != null) {
      try {
        final resultPath = await _service.exportStationPriceConfigs(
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

  // 导出全部电价配置
  Future<void> _exportAllData() async {
    final savePath = await _selectSavePath(
      'xlsx',
      '全部电价配置导出_${DateTime.now().toString().substring(0, 10)}.xlsx',
    );
    if (savePath != null) {
      try {
        final resultPath = await _service.exportAllPriceConfigs(savePath);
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '电价配置 - ${widget.selectedStation.name}',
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
                child: const Text('导出当前电站电价配置'),
              ),
              PopupMenuItem(
                onTap: _exportAllData,
                child: const Text('导出全部电价配置'),
              ),
            ],
          ),

          const SizedBox(width: 8),

          ElevatedButton(
            onPressed: _showNewPriceConfigDialog,
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.white,
              textStyle: const TextStyle(fontSize: 14),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            child: const Text('新建电价配置'),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 电价配置列表
                  _priceConfigs.isEmpty
                      ? const Center(child: Text('暂无电价配置'))
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: _priceConfigs.length,
                          itemBuilder: (context, index) {
                            final config = _priceConfigs[index];
                            return Card(
                              elevation: 2,
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              config.priceType ==
                                                      PriceType.customer
                                                  ? '客户电价'
                                                  : '上网电价',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              '¥${config.price.toStringAsFixed(4)}/度',
                                              style: const TextStyle(
                                                color: Colors.blue,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Row(
                                          children: [
                                            TextButton(
                                              onPressed: () =>
                                                  _showEditPriceConfigDialog(
                                                    config,
                                                  ),
                                              child: const Text('修改'),
                                            ),
                                            TextButton(
                                              onPressed: () async {
                                                // 在异步操作前获取ScaffoldMessenger
                                                final scaffoldMessenger =
                                                    ScaffoldMessenger.of(
                                                      context,
                                                    );
                                                final bool?
                                                confirmDelete = await showDialog<bool>(
                                                  context: context,
                                                  builder: (BuildContext context) {
                                                    return AlertDialog(
                                                      title: const Text('确认删除'),
                                                      content: Text(
                                                        '确定要删除此电价配置吗？\n'
                                                        '类型: ${config.priceType == PriceType.customer ? '客户电价' : '上网电价'}\n'
                                                        '价格: ¥${config.price.toStringAsFixed(4)}/度\n'
                                                        '生效期: ${config.startMonth} 至 ${config.endMonth}',
                                                      ),
                                                      actions: <Widget>[
                                                        TextButton(
                                                          child: const Text(
                                                            '取消',
                                                          ),
                                                          onPressed: () {
                                                            Navigator.of(
                                                              context,
                                                            ).pop(false);
                                                          },
                                                        ),
                                                        TextButton(
                                                          child: const Text(
                                                            '删除',
                                                            style: TextStyle(
                                                              color: Colors.red,
                                                            ),
                                                          ),
                                                          onPressed: () {
                                                            Navigator.of(
                                                              context,
                                                            ).pop(true);
                                                          },
                                                        ),
                                                      ],
                                                    );
                                                  },
                                                );

                                                // 如果用户确认删除
                                                if (confirmDelete == true) {
                                                  await _service
                                                      .deletePriceConfig(
                                                        config.key,
                                                      );
                                                  _loadPriceConfigs();
                                                  scaffoldMessenger
                                                      .showSnackBar(
                                                        const SnackBar(
                                                          content: Text(
                                                            '电价配置已删除',
                                                          ),
                                                        ),
                                                      );
                                                }
                                              },
                                              style: TextButton.styleFrom(
                                                foregroundColor: Colors.red,
                                              ),
                                              child: const Text('删除'),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          '生效期: ${config.startMonth} 至 ${config.endMonth}',
                                        ),
                                        Text(
                                          '创建时间: ${DateFormat('yyyy-MM-dd HH:mm:ss').format(config.createdAt)}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (config.remark != null) ...[
                                      const SizedBox(height: 4),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text('备注: ${config.remark}'),
                                          if (config.lastModifiedAt != null)
                                            Text(
                                              '修改时间: ${DateFormat('yyyy-MM-dd HH:mm:ss').format(config.lastModifiedAt!)}',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey[600],
                                              ),
                                            ),
                                        ],
                                      ),
                                    ] else if (config.lastModifiedAt !=
                                        null) ...[
                                      const SizedBox(height: 4),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: Text(
                                          '修改时间: ${DateFormat('yyyy-MM-dd HH:mm:ss').format(config.lastModifiedAt!)}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ],
              ),
            ),
    );
  }
}
