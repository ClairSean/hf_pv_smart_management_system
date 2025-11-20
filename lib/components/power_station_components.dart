import 'package:flutter/material.dart';
import '../models/power_station_data.dart';
import '../services/power_station_service.dart';

// 电站信息表单组件
class PowerStationForm extends StatefulWidget {
  final PowerStation? station;
  final Function(PowerStation) onSubmit;
  final List<PowerStation> existingStations;

  const PowerStationForm({
    super.key,
    this.station,
    required this.onSubmit,
    required this.existingStations,
  });

  @override
  State<PowerStationForm> createState() => _PowerStationFormState();
}

class _PowerStationFormState extends State<PowerStationForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _stationIdController = TextEditingController();
  final _capacityController = TextEditingController();
  final _installationDateController = TextEditingController();
  final _gridConnectionDateController = TextEditingController();
  final _inverterCountController = TextEditingController();
  final _componentTypeController = TextEditingController();
  final _componentCountController = TextEditingController();
  final _expectedAnnualOutputController = TextEditingController();
  final _addressController = TextEditingController();
  final _contactPersonController = TextEditingController();
  final _contactNumberController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // 如果是编辑模式，填充现有数据
    if (widget.station != null) {
      _fillFormWithData(widget.station!);
    }
  }

  void _fillFormWithData(PowerStation station) {
    _nameController.text = station.name;
    _stationIdController.text = station.id;
    _capacityController.text = station.capacity.toString();
    _installationDateController.text = _formatDate(station.installationDate);
    _gridConnectionDateController.text = _formatDate(
      station.gridConnectionDate,
    );
    _inverterCountController.text = station.inverterCount.toString();
    _componentTypeController.text = station.componentType;
    _componentCountController.text = station.componentCount.toString();
    _expectedAnnualOutputController.text = station.expectedAnnualOutput
        .toString();
    _addressController.text = station.address;
    _contactPersonController.text = station.contactPerson;
    _contactNumberController.text = station.contactNumber;
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  // 日期选择器
  Future<void> _selectDate(
    BuildContext context,
    TextEditingController controller,
  ) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      locale: const Locale('zh', 'CN'),
    );
    if (picked != null) {
      setState(() {
        controller.text = _formatDate(picked);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 使用Wrap实现多列布局，设置runSpacing和spacing控制间距
              Wrap(
                runSpacing: 12,
                spacing: 12,
                children: [
                  // 电站编号、名称、容量等字段 - 占1/2或1/3宽度
                  SizedBox(
                    width: MediaQuery.of(context).size.width > 600
                        ? 300
                        : MediaQuery.of(context).size.width > 900
                        ? 250
                        : 200,
                    child: _buildTextFormField(
                      controller: _stationIdController,
                      labelText: '电站编号',
                      hintText: '请输入电站编号（留空自动生成）',
                      readOnly: widget.station != null,
                      style: widget.station != null
                          ? TextStyle(color: Colors.grey[600])
                          : null,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return '请输入电站编号';
                        }

                        // 检查是否与已存在的电站编号重复
                        bool isDuplicate = widget.existingStations.any((
                          station,
                        ) {
                          if (widget.station != null) {
                            // 编辑模式：排除当前正在编辑的电站
                            return station.id == value &&
                                station.id != widget.station!.id;
                          } else {
                            // 新建模式：只要存在相同ID就重复
                            return station.id == value;
                          }
                        });
                        if (isDuplicate) {
                          return '该电站编号已存在，请更换';
                        }

                        return null;
                      },
                    ),
                  ),

                  SizedBox(
                    width: MediaQuery.of(context).size.width < 600
                        ? 200
                        : MediaQuery.of(context).size.width < 900
                        ? 250
                        : 300,
                    child: _buildTextFormField(
                      controller: _nameController,
                      labelText: '电站名称',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return '请输入电站名称';
                        }
                        return null;
                      },
                    ),
                  ),

                  SizedBox(
                    width: MediaQuery.of(context).size.width < 600
                        ? 200
                        : MediaQuery.of(context).size.width < 900
                        ? 250
                        : 300,
                    child: _buildTextFormField(
                      controller: _capacityController,
                      suffixText: 'kWp',
                      labelText: '装机容量',
                      hintText: '如：100',
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return '请输入装机容量';
                        }
                        final double? capacity = double.tryParse(value);
                        if (capacity == null || capacity < 0) {
                          return '请输入大于等于0的数字';
                        }
                        return null;
                      },
                    ),
                  ),

                  SizedBox(
                    width: MediaQuery.of(context).size.width < 600
                        ? 200
                        : MediaQuery.of(context).size.width < 900
                        ? 250
                        : 300,
                    child: _buildDateField(
                      controller: _installationDateController,
                      labelText: '安装日期',
                      hintText: 'yyyy-mm-dd',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return '请输入安装日期';
                        }
                        // 验证日期格式
                        final dateRegExp = RegExp(r'^\d{4}-\d{2}-\d{2}$');
                        if (!dateRegExp.hasMatch(value)) {
                          return '请输入正确的日期格式 (yyyy-mm-dd)';
                        }
                        return null;
                      },
                    ),
                  ),

                  SizedBox(
                    width: MediaQuery.of(context).size.width < 600
                        ? 200
                        : MediaQuery.of(context).size.width < 900
                        ? 250
                        : 300,
                    child: _buildDateField(
                      controller: _gridConnectionDateController,
                      labelText: '并网日期',
                      hintText: 'yyyy-mm-dd',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return '请输入并网日期';
                        }
                        // 验证日期格式
                        final dateRegExp = RegExp(r'^\d{4}-\d{2}-\d{2}$');
                        if (!dateRegExp.hasMatch(value)) {
                          return '请输入正确的日期格式 (yyyy-mm-dd)';
                        }
                        return null;
                      },
                    ),
                  ),

                  SizedBox(
                    width: MediaQuery.of(context).size.width < 600
                        ? 200
                        : MediaQuery.of(context).size.width < 900
                        ? 250
                        : 300,
                    child: _buildTextFormField(
                      controller: _inverterCountController,
                      suffixText: '台',
                      labelText: '逆变器数量',
                      hintText: '如：5',
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return '请输入逆变器数量';
                        }
                        final int? count = int.tryParse(value);
                        if (count == null || count < 0) {
                          return '请输入大于等于0的整数';
                        }
                        return null;
                      },
                    ),
                  ),

                  SizedBox(
                    width: MediaQuery.of(context).size.width < 600
                        ? 200
                        : MediaQuery.of(context).size.width < 900
                        ? 250
                        : 300,
                    child: _buildTextFormField(
                      controller: _componentTypeController,
                      labelText: '组件型号',
                      hintText: '如：单晶硅',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return '请输入组件型号';
                        }
                        return null;
                      },
                    ),
                  ),

                  SizedBox(
                    width: MediaQuery.of(context).size.width < 600
                        ? 200
                        : MediaQuery.of(context).size.width < 900
                        ? 250
                        : 300,
                    child: _buildTextFormField(
                      controller: _componentCountController,
                      suffixText: '块',
                      labelText: '组件数量',
                      hintText: '如：320',
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return '请输入组件数量';
                        }
                        final int? count = int.tryParse(value);
                        if (count == null || count < 0) {
                          return '请输入大于等于0的整数';
                        }
                        return null;
                      },
                    ),
                  ),

                  SizedBox(
                    width: MediaQuery.of(context).size.width < 600
                        ? 200
                        : MediaQuery.of(context).size.width < 900
                        ? 250
                        : 300,
                    child: _buildTextFormField(
                      controller: _expectedAnnualOutputController,
                      suffixText: '万千瓦时',
                      labelText: '预计年发电量',
                      hintText: '如：12',
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return '请输入预计年发电量';
                        }
                        final double? output = double.tryParse(value);
                        if (output == null || output < 0) {
                          return '请输入大于等于0的数字';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),

              // 地址输入框单独占一行
              _buildTextFormField(
                controller: _addressController,
                labelText: '地址',
                hintText: '如：中国河北省衡水市桃城区',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return '请输入地址';
                  }
                  return null;
                },
                maxLines: 2,
              ),

              // 联系方式部分继续使用Wrap布局
              Wrap(
                runSpacing: 12,
                spacing: 12,
                children: [
                  SizedBox(
                    width: MediaQuery.of(context).size.width < 600
                        ? 200
                        : MediaQuery.of(context).size.width < 900
                        ? 250
                        : 300,
                    child: _buildTextFormField(
                      controller: _contactPersonController,
                      labelText: '负责人',
                      hintText: '如：张三',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return '请输入负责人姓名';
                        }
                        return null;
                      },
                    ),
                  ),

                  SizedBox(
                    width: MediaQuery.of(context).size.width < 600
                        ? 200
                        : MediaQuery.of(context).size.width < 900
                        ? 250
                        : 300,
                    child: _buildTextFormField(
                      controller: _contactNumberController,
                      labelText: '联系方式',
                      hintText: '如：13800138000',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return '请输入联系方式';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _submitForm,
                child: Text(widget.station != null ? '保存' : '提交'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateField({
    required TextEditingController controller,
    required String labelText,
    String? hintText,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: labelText,
          hintText: hintText,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          suffixIcon: IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () => _selectDate(context, controller),
          ),
        ),
        validator: validator,
        readOnly: false,
      ),
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String labelText,
    String? hintText,
    String? Function(String?)? validator,
    int maxLines = 1,
    String? suffixText,
    TextInputType? keyboardType,
    bool readOnly = false,
    TextStyle? style,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: labelText,
          hintText: hintText,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          suffixText: suffixText,
        ),
        validator: validator,
        maxLines: maxLines,
        keyboardType: keyboardType,
        readOnly: readOnly,
        style: style,
      ),
    );
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      try {
        PowerStation powerStation;

        // 编辑模式：更新现有对象
        if (widget.station != null) {
          powerStation = widget.station!;
          //powerStation.id = _stationIdController.text;
          powerStation.name = _nameController.text;
          powerStation.capacity = double.parse(_capacityController.text);
          powerStation.installationDate = DateTime.parse(
            _installationDateController.text,
          );
          powerStation.gridConnectionDate = DateTime.parse(
            _gridConnectionDateController.text,
          );
          powerStation.inverterCount = int.parse(_inverterCountController.text);
          powerStation.componentType = _componentTypeController.text;
          powerStation.componentCount = int.parse(
            _componentCountController.text,
          );
          powerStation.expectedAnnualOutput = double.parse(
            _expectedAnnualOutputController.text,
          );
          powerStation.address = _addressController.text;
          powerStation.contactPerson = _contactPersonController.text;
          powerStation.contactNumber = _contactNumberController.text;
          powerStation.lastModifiedAt = DateTime.now();
        }
        // 新建模式：创建新对象
        else {
          powerStation = PowerStation(
            id: _stationIdController.text,
            name: _nameController.text,
            capacity: double.parse(_capacityController.text),
            installationDate: DateTime.parse(_installationDateController.text),
            gridConnectionDate: DateTime.parse(
              _gridConnectionDateController.text,
            ),
            inverterCount: int.parse(_inverterCountController.text),
            componentType: _componentTypeController.text,
            componentCount: int.parse(_componentCountController.text),
            expectedAnnualOutput: double.parse(
              _expectedAnnualOutputController.text,
            ),
            address: _addressController.text,
            contactPerson: _contactPersonController.text,
            contactNumber: _contactNumberController.text,
          );
        }

        widget.onSubmit(powerStation);
      } catch (e) {
        print(e);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('数据格式错误，请检查输入')));
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _stationIdController.dispose();
    _capacityController.dispose();
    _installationDateController.dispose();
    _gridConnectionDateController.dispose();
    _inverterCountController.dispose();
    _componentTypeController.dispose();
    _componentCountController.dispose();
    _expectedAnnualOutputController.dispose();
    _addressController.dispose();
    _contactPersonController.dispose();
    _contactNumberController.dispose();
    super.dispose();
  }
}

// 电站信息卡片组件 - 修改为StatefulWidget
class PowerStationCard extends StatefulWidget {
  final PowerStation station;
  final Function(BuildContext, PowerStation) onEdit;
  final Function(BuildContext, PowerStation) onDelete;

  const PowerStationCard({
    super.key,
    required this.station,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<PowerStationCard> createState() => _PowerStationCardState();
}

class _PowerStationCardState extends State<PowerStationCard> {
  // 控制卡片展开状态的变量
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // 点击卡片切换展开/折叠状态
      onTap: () {
        setState(() {
          isExpanded = !isExpanded;
        });
      },
      child: Card(
        elevation: 2,
        margin: const EdgeInsets.symmetric(vertical: 8),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 电站名称标题行 - 添加编辑和删除按钮
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.station.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => widget.onEdit(context, widget.station),
                        tooltip: '编辑电站',
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () =>
                            widget.onDelete(context, widget.station),
                        tooltip: '删除电站',
                      ),
                    ],
                  ),
                ],
              ),

              // 如果卡片展开，显示完整信息
              if (isExpanded) ...[
                const SizedBox(height: 16),

                // 主要信息区
                LayoutBuilder(
                  builder: (context, constraints) {
                    final int columns = constraints.maxWidth > 600 ? 3 : 2;
                    final double itemWidth =
                        (constraints.maxWidth - (columns - 1) * 20) / columns;

                    return Wrap(
                      spacing: 20, // 横向间距
                      runSpacing: 16, // 纵向间距（固定值）
                      children: [
                        // 添加电站编号显示
                        SizedBox(
                          width: itemWidth,
                          child: _buildInfoRowWithValue(
                            "电站编号",
                            widget.station.id,
                            isImportant: false,
                          ),
                        ),

                        // 现有信息显示
                        SizedBox(
                          width: itemWidth,
                          child: _buildInfoRowWithValue(
                            "装机容量",
                            '${widget.station.capacity} kWp',
                            isImportant: true,
                          ),
                        ),
                        SizedBox(
                          width: itemWidth,
                          child: _buildInfoRowWithValue(
                            "预计年发电量",
                            '${widget.station.expectedAnnualOutput} 万千瓦时',
                            isImportant: true,
                          ),
                        ),
                        SizedBox(
                          width: itemWidth,
                          child: _buildInfoRowWithValue(
                            "逆变器数量",
                            '${widget.station.inverterCount} 台',
                          ),
                        ),
                        SizedBox(
                          width: itemWidth,
                          child: _buildInfoRowWithValue(
                            "组件数量",
                            '${widget.station.componentCount} 块',
                          ),
                        ),
                        SizedBox(
                          width: itemWidth,
                          child: _buildInfoRowWithValue(
                            "组件型号",
                            widget.station.componentType,
                          ),
                        ),
                        SizedBox(
                          width: itemWidth,
                          child: _buildInfoRowWithValue(
                            "地址",
                            widget.station.address,
                            maxLines: 2,
                          ),
                        ),
                        SizedBox(
                          width: itemWidth,
                          child: _buildInfoRowWithValue(
                            "负责人",
                            widget.station.contactPerson,
                          ),
                        ),
                        SizedBox(
                          width: itemWidth,
                          child: _buildInfoRowWithValue(
                            "联系方式",
                            widget.station.contactNumber,
                          ),
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 16),
                // 时间信息区
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildTimeInfo(
                        "安装日期",
                        _formatDate(widget.station.installationDate),
                      ),
                      _buildTimeInfo(
                        "并网日期",
                        _formatDate(widget.station.gridConnectionDate),
                      ),
                      _buildTimeInfo(
                        "创建时间",
                        _formatDateTime(widget.station.createdAt),
                      ),
                      _buildTimeInfo(
                        "修改时间",
                        _formatDateTime(widget.station.lastModifiedAt),
                      ),
                    ],
                  ),
                ),
              ],
              // 如果卡片未展开，添加提示
              if (!isExpanded) ...[
                const SizedBox(height: 8),
                Text(
                  "点击查看详情......",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[500],
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  String _formatDateTime(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}:${date.second.toString().padLeft(2, '0')}';
  }

  // 构建信息行的辅助方法
  Widget _buildInfoRowWithValue(
    String label,
    String value, {
    bool isImportant = false,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.grey,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: isImportant ? 18 : 16,
            fontWeight: isImportant ? FontWeight.bold : FontWeight.normal,
            color: isImportant ? Colors.blue : Colors.black87,
          ),
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  // 构建时间信息的辅助方法
  Widget _buildTimeInfo(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: Colors.grey)),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(fontSize: 14, color: Colors.black87),
        ),
      ],
    );
  }
}

// 回收站组件
class RecycleBinDialog extends StatefulWidget {
  final PowerStationService service;
  final VoidCallback onStationsUpdated;

  const RecycleBinDialog({
    super.key,
    required this.service,
    required this.onStationsUpdated,
  });

  @override
  State<RecycleBinDialog> createState() => _RecycleBinDialogState();
}

class _RecycleBinDialogState extends State<RecycleBinDialog> {
  List<PowerStation> _deletedStations = [];

  @override
  void initState() {
    super.initState();
    _loadDeletedStations();
  }

  void _loadDeletedStations() {
    _deletedStations = widget.service.loadDeletedPowerStations();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('回收站'),
      content: Container(
        width: double.maxFinite,
        constraints: const BoxConstraints(maxHeight: 400),
        child: _deletedStations.isEmpty
            ? const Center(child: Text('回收站是空的'))
            : ListView.builder(
                itemCount: _deletedStations.length,
                itemBuilder: (context, index) {
                  final station = _deletedStations[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                station.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text('容量: ${station.capacity} kWp'),
                            ],
                          ),
                          ElevatedButton(
                            onPressed: () => _restoreStation(station),
                            child: const Text('还原'),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('关闭'),
        ),
      ],
    );
  }

  void _restoreStation(PowerStation station) {
    widget.service.restoreStation(station);
    setState(() {
      _deletedStations.removeWhere((s) => s.id == station.id);
    });
    widget.onStationsUpdated();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('已还原电站: ${station.name}')));
  }
}
