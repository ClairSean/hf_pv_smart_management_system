// 修复导入语句
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../../models/power_station_data.dart';
import '../../services/power_station_service.dart';
import '../../components/power_station_components.dart';

class PowerStationPage extends StatefulWidget {
  const PowerStationPage({super.key, this.onStationsUpdated});

  final VoidCallback? onStationsUpdated;

  @override
  State<PowerStationPage> createState() => _PowerStationPageState();
}

class _PowerStationPageState extends State<PowerStationPage> {
  final PowerStationService _service = PowerStationService();
  List<PowerStation> _stationsList = [];

  @override
  void initState() {
    super.initState();
    _initHive();
  }

  Future<void> _initHive() async {
    await _service.initHive();
    _loadPowerStationData();
  }

  void _loadPowerStationData() {
    setState(() {
      _stationsList = _service.loadPowerStationData();
    });
  }

  void _showNewStationDialog() {
    _loadPowerStationData();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('新建电站'),
        content: PowerStationForm(
          existingStations: _stationsList,
          onSubmit: (newStation) {
            _service.saveNewStation(newStation);
            Navigator.of(context).pop();
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('电站创建成功')));
            _loadPowerStationData();
            widget.onStationsUpdated?.call();
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
        ],
      ),
    );
  }

  // 1. 修改_showEditStationDialog方法，添加BuildContext参数
  void _showEditStationDialog(BuildContext context, PowerStation station) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('编辑电站'),
        content: PowerStationForm(
          station: station,
          existingStations: _stationsList,
          onSubmit: (updatedStation) {
            _service.updateStation(updatedStation);
            Navigator.of(context).pop();
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('电站信息更新成功')));
            _loadPowerStationData();
            widget.onStationsUpdated?.call();
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
        ],
      ),
    );
  }

  // 2. 添加_deleteStation方法
  void _deleteStation(PowerStation station) {
    _service.deleteStation(station);
    _loadPowerStationData();
    widget.onStationsUpdated?.call();
  }

  void _confirmDeleteStation(BuildContext context, PowerStation station) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('确认删除'),
          content: Text('确定要删除电站 "${station.name}" 的信息吗？删除后可在回收站中恢复。'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () {
                _deleteStation(station);
                Navigator.of(context).pop();
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('电站信息已删除')));
              },
              child: const Text('删除', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  // 首先确保导入了RecycleBinDialog组件
  // 在文件顶部的import部分添加：
  // import '../../components/power_station_components.dart';

  // 然后修改_showRecycleBinDialog方法：
  void _showRecycleBinDialog() {
    showDialog(
      context: context,
      builder: (context) => RecycleBinDialog(
        service: _service,
        onStationsUpdated: () {
          _loadPowerStationData();
          widget.onStationsUpdated?.call();
        },
      ),
    );
  }

  // 删除从第131行到第308行的三个未使用方法：_downloadTemplate、_exportData和_importData
  // 保留其他代码不变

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
            '电站信息导入导出模板_${DateTime.now().toString().substring(0, 10)}.$extension',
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '电站信息',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                Row(
                  children: [
                    // 下载模板按钮 - 只保留XLSX模板
                    IconButton(
                      tooltip: '下载XLSX模板',
                      icon: const Icon(Icons.file_download),
                      onPressed: () async {
                        final savePath = await _selectSavePath('xlsx');
                        if (savePath != null) {
                          try {
                            await _service.downloadTemplate(savePath);
                            if (mounted) {
                              ScaffoldMessenger.of(this.context).showSnackBar(
                                SnackBar(content: Text('模板下载成功：$savePath')),
                              );
                            }
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(this.context).showSnackBar(
                                SnackBar(content: Text('模板下载失败：$e')),
                              );
                            }
                          }
                        }
                      },
                    ),
                    const SizedBox(width: 8),

                    // 导入按钮 - 只保留XLSX导入
                    IconButton(
                      tooltip: '导入XLSX数据',
                      icon: const Icon(Icons.file_upload),
                      onPressed: () async {
                        final file = await _selectFile('xlsx');
                        if (file != null) {
                          try {
                            final importedCount = await _service.importStations(
                              file,
                            );
                            _loadPowerStationData();
                            widget.onStationsUpdated?.call();
                            if (mounted) {
                              ScaffoldMessenger.of(this.context).showSnackBar(
                                SnackBar(
                                  content: Text('导入成功，共导入 $importedCount 条数据'),
                                ),
                              );
                            }
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(this.context).showSnackBar(
                                SnackBar(content: Text('导入失败：$e')),
                              );
                            }
                          }
                        }
                      },
                    ),
                    const SizedBox(width: 8),

                    // 导出按钮 - 只保留XLSX导出
                    IconButton(
                      tooltip: '导出XLSX数据',
                      icon: const Icon(Icons.save_alt),
                      onPressed: () async {
                        final savePath = await _selectSavePath(
                          'xlsx',
                          '电站信息导出_${DateTime.now().toString().substring(0, 10)}.xlsx',
                        );
                        if (savePath != null) {
                          try {
                            final resultPath = await _service.exportStations(
                              savePath,
                            );
                            if (mounted) {
                              ScaffoldMessenger.of(this.context).showSnackBar(
                                SnackBar(content: Text('导出成功：$resultPath')),
                              );
                            }
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(this.context).showSnackBar(
                                SnackBar(content: Text('导出失败：$e')),
                              );
                            }
                          }
                        }
                      },
                    ),
                    const SizedBox(width: 8),

                    // 回收站按钮
                    IconButton(
                      icon: const Icon(Icons.restore_from_trash),
                      onPressed: _showRecycleBinDialog,
                      tooltip: '回收站',
                      color: Colors.orange,
                    ),
                    const SizedBox(width: 8),

                    // 新建电站按钮
                    ElevatedButton(
                      onPressed: _showNewStationDialog,
                      child: const Text('新建电站'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            // 显示所有电站信息
            Expanded(
              child: _stationsList.isEmpty
                  ? const Center(child: Text('暂无电站信息，请点击"新建电站"添加'))
                  : ListView.builder(
                      itemCount: _stationsList.length,
                      itemBuilder: (context, index) {
                        final station = _stationsList[index];
                        return PowerStationCard(
                          station: station,
                          onEdit: _showEditStationDialog,
                          onDelete: _confirmDeleteStation,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
