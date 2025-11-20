// 删除不需要的导入
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:hf_pv_smart_management_system/pages/modules/home_dashboard_page.dart';
import 'package:hf_pv_smart_management_system/pages/modules/power_station_page.dart';
import 'package:hf_pv_smart_management_system/pages/modules/price_config_page.dart';
import 'package:hf_pv_smart_management_system/models/power_station_data.dart';
// 在导入部分添加新页面的导入
import 'package:hf_pv_smart_management_system/pages/modules/power_generation_page.dart';
import 'package:hf_pv_smart_management_system/pages/modules/settlement_record_page.dart';

// 主页面组件（包含导航栏和内容区域）
class MainPage extends StatefulWidget {
  const MainPage({super.key, required this.title});

  final String title;

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedNavIndex = 0; // 0=主页，1=电站信息，2=电价配置
  PowerStation? _selectedStation; // 选中的电站
  List<PowerStation> _stations = []; // 电站列表
  late Box<PowerStation> _powerStationBox; // Hive盒子引用

  @override
  void initState() {
    super.initState();
    // 初始化Hive盒子
    _powerStationBox = Hive.box<PowerStation>('powerStationBox');
    // 加载电站数据
    _loadStations();
  }

  // 加载电站数据
  void _loadStations() {
    // 获取所有未删除的电站
    _stations = _powerStationBox.values
        .where((station) => station.isDeleted != true)
        .toList();

    // 检查当前选中的电站是否仍然有效
    if (_selectedStation != null) {
      // 检查_selectedStation是否在_stations列表中存在
      bool isStationValid = _stations.any(
        (station) => station.key == _selectedStation!.key,
      );

      if (!isStationValid) {
        // 如果当前选中的电站已被删除，重置为null
        setState(() {
          _selectedStation = null;
        });
      }
    }

    // 如果有电站且没有选中的电站，默认选中第一个
    if (_stations.isNotEmpty && _selectedStation == null) {
      setState(() {
        _selectedStation = _stations.first;
      });
    }
  }

  // 切换导航回调
  void _onNavDestinationSelected(int index) {
    setState(() {
      _selectedNavIndex = index;
    });
  }

  // 切换电站回调
  void _onStationChanged(PowerStation? station) {
    setState(() {
      _selectedStation = station;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(widget.title),
            // 添加电站选择区域，包含标签和下拉框
            Row(
              children: [
                // 添加"当前电站"标签，使用Theme设置字体大小
                Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: Text(
                    '当前电站：',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
                // 电站选择下拉按钮
                DropdownButton<PowerStation>(
                  value: _selectedStation,
                  hint: const Text('选择电站'),
                  onChanged: _onStationChanged,
                  items: _stations.map((station) {
                    return DropdownMenuItem<PowerStation>(
                      value: station,
                      child: Text(station.name),
                    );
                  }).toList(),
                  // 自定义下拉按钮样式
                  style: const TextStyle(color: Colors.black),
                  dropdownColor: Colors.white,
                  icon: const Icon(Icons.arrow_downward),
                  iconSize: 24,
                  elevation: 4,
                ),
              ],
            ),
          ],
        ),
      ),
      body: Row(
        children: [
          // 左侧导航栏
          NavigationRail(
            selectedIndex: _selectedNavIndex,
            onDestinationSelected: _onNavDestinationSelected,
            destinations: const [
              // 导航选项1：主页
              NavigationRailDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: Text('主页'),
              ),
              // 导航选项2：电站信息
              NavigationRailDestination(
                icon: Icon(Icons.factory_outlined),
                selectedIcon: Icon(Icons.factory),
                label: Text('电站信息'),
              ),
              // 导航选项3：电价配置
              NavigationRailDestination(
                icon: Icon(Icons.currency_exchange_outlined),
                selectedIcon: Icon(Icons.currency_exchange),
                label: Text('电价配置'),
              ),
              // 导航选项4：发电数据
              NavigationRailDestination(
                icon: Icon(Icons.bolt_outlined),
                selectedIcon: Icon(Icons.bolt),
                label: Text('发电数据'),
              ),
              // 导航选项5：结算登记
              NavigationRailDestination(
                icon: Icon(Icons.calculate_outlined),
                selectedIcon: Icon(Icons.calculate),
                label: Text('结算登记'),
              ),
            ],
          ),
          // 右侧内容区
          Expanded(child: _pages[_selectedNavIndex]),
        ],
      ),
    );
  }

  // 页面列表
  List<Widget> get _pages {
    return [
      const HomeDashboardPage(),
      PowerStationPage(
        onStationsUpdated: () {
          setState(() {
            _loadStations();
          });
        },
      ),
      _selectedStation != null
          ? ElectricityPriceConfigPage(selectedStation: _selectedStation!)
          : const Center(child: Text('请先选择电站')),
      _selectedStation != null
          ? PowerGenerationPage(selectedStation: _selectedStation!)
          : const Center(child: Text('请先选择电站')),
      // 添加结算登记页面
      _selectedStation != null
          ? SettlementRecordPage(selectedStation: _selectedStation!)
          : const Center(child: Text('请先选择电站')),
    ];
  }
}
