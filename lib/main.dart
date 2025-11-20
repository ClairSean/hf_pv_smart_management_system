import 'dart:io'; // 确保导入了dart:io库
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:window_manager/window_manager.dart';

import 'package:hf_pv_smart_management_system/pages/main_page.dart';
import 'package:hf_pv_smart_management_system/models/power_station_data.dart';
import 'package:hf_pv_smart_management_system/models/price_config_data.dart';
import 'package:hf_pv_smart_management_system/models/power_generation_data.dart';
import 'package:hf_pv_smart_management_system/models/settlement_record_data.dart';

// 应用入口点
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 初始化窗口管理器
  await windowManager.ensureInitialized();

  // 设置窗口最小尺寸
  WindowOptions windowOptions = const WindowOptions(
    minimumSize: Size(1280, 720),
  );
  await windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });

  // 初始化Hive - 修改这部分代码
  final appSupportDirectory = await getApplicationSupportDirectory();

  // 应用程序支持目录（不会被用户轻易发现）
  final customHiveDirectory = Directory(
    '${appSupportDirectory.path}/hive_data',
  );
  // 添加这行代码来打印实际路径
  // ignore: avoid_print
  print('Hive数据目录: ${appSupportDirectory.path}/hive_data');
  if (!await customHiveDirectory.exists()) {
    await customHiveDirectory.create(recursive: true);
  }

  // 使用自定义目录初始化Hive
  await Hive.initFlutter(customHiveDirectory.path);

  // 注册适配器
  Hive.registerAdapter(PowerStationAdapter());
  Hive.registerAdapter(ElectricityPriceConfigAdapter());
  Hive.registerAdapter(PriceTypeAdapter());
  Hive.registerAdapter(PowerGenerationDataAdapter());
  Hive.registerAdapter(SettlementRecordAdapter());
  Hive.registerAdapter(SettlementStatusAdapter());

  // 打开盒子
  await Hive.openBox<PowerStation>('powerStationBox');
  await Hive.openBox<ElectricityPriceConfig>('electricityPriceConfigBox');
  await Hive.openBox<PowerGenerationData>(
    'powerGenerationDataBox',
  ); // 新增：打开发电数据盒子
  // 新增：打开结算记录盒子
  await Hive.openBox<SettlementRecord>('settlementRecordBox');

  runApp(const MyApp());
}

// 应用主组件（包含主题配置）
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '衡丰光伏电站智能管理系统',
      // 添加中文本地化支持
      supportedLocales: const [Locale('zh', 'CN')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0D9488), // 主色：深青绿色
          primary: const Color(0xFF0D9488),
          onPrimary: Colors.white,
          surface: Colors.white,
          onSurface: const Color(0xFF1F2937),
        ),
        // 配置导航栏选中样式（统一主题）
        navigationRailTheme: NavigationRailThemeData(
          selectedIconTheme: const IconThemeData(color: Colors.white), // 选中图标色
          selectedLabelTextStyle: TextStyle(color: Colors.grey[800]), // 选中文字色
          unselectedIconTheme: IconThemeData(color: Colors.grey[600]), // 未选中图标色
          unselectedLabelTextStyle: TextStyle(
            color: Colors.grey[500],
          ), // 未选中文字色
          labelType: NavigationRailLabelType.all, // 始终显示文字标签
        ),
      ),
      home: const MainPage(title: '衡丰光伏电站智能管理系统'),
    );
  }
}
