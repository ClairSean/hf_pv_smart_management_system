// 主页内容组件
import 'package:flutter/material.dart';

import '../../services/home_dashboard_service.dart';
import '../../components/home_dashboard_components.dart';

class HomeDashboardPage extends StatefulWidget {
  const HomeDashboardPage({super.key});

  @override
  State<HomeDashboardPage> createState() => _HomeDashboardPageState();
}

class _HomeDashboardPageState extends State<HomeDashboardPage> {
  final _dashboardService = HomeDashboardService();

  // 仪表盘数据
  Map<String, double> _dashboardData = {
    'lastMonthTotalGeneration': 0.0,
    'currentYearTotalGeneration': 0.0,
    'totalGridExport': 0.0,
    'totalCustomerUsage': 0.0,
    'activeStationCount': 0.0,
    'totalCapacity': 0.0,
    'pendingSettlementAmount': 0.0,
    'settledAmount': 0.0,
  };

  // 待办事项数据
  List<Map<String, dynamic>> _pendingTasks = [];

  // 最近活动数据
  List<Map<String, dynamic>> _recentActivities = [];

  @override
  void initState() {
    super.initState();

    // 加载数据
    _loadAllData();
  }

  // 加载所有数据
  void _loadAllData() {
    setState(() {
      _dashboardData = _dashboardService.loadDashboardData();
      _pendingTasks = _dashboardService.loadPendingTasks();
      _recentActivities = _dashboardService.loadRecentActivities();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 页面标题
              const Text(
                '数据概览仪表盘',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              // 数据卡片网格
              SizedBox(
                height: 90, // 设置固定高度
                child: GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 4,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  children: [
                    DataCard(
                      title: '上月合计发电量',
                      value: _dashboardData['lastMonthTotalGeneration']!,
                      unit: 'kWh',
                      icon: Icons.bolt,
                    ),
                    DataCard(
                      title: '本年累计发电量',
                      value: _dashboardData['currentYearTotalGeneration']!,
                      unit: 'kWh',
                      icon: Icons.calendar_month,
                    ),
                    DataCard(
                      title: '活跃电站数量',
                      value: _dashboardData['activeStationCount']!,
                      unit: '座',
                      icon: Icons.factory,
                    ),
                    DataCard(
                      title: '总装机容量',
                      value: _dashboardData['totalCapacity']!,
                      unit: 'kWp',
                      icon: Icons.calculate,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // 电量分布图表和财务概览
              Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '电量分布图表',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              height: 250,
                              child: EnergyDistributionChart(
                                totalGridExport:
                                    _dashboardData['totalGridExport']!,
                                totalCustomerUsage:
                                    _dashboardData['totalCustomerUsage']!,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 12,
                                      height: 12,
                                      color: const Color(0xFF7DD3FC),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '客户用电量: ${_dashboardData['totalCustomerUsage']!.toStringAsFixed(0)} kWh',
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 16),
                                Row(
                                  children: [
                                    Container(
                                      width: 12,
                                      height: 12,
                                      color: const Color(0xFF0D9488),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '上网电量: ${_dashboardData['totalGridExport']!.toStringAsFixed(0)} kWh',
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 1,
                    child: Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '财务概览',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              height: 286,
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  DataCard(
                                    title: '待结算金额',
                                    value:
                                        _dashboardData['pendingSettlementAmount']!,
                                    unit: '元',
                                    icon: Icons.money_off,
                                  ),
                                  DataCard(
                                    title: '已结算金额',
                                    value: _dashboardData['settledAmount']!,
                                    unit: '元',
                                    icon: Icons.money,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // 待办事项和最近活动
              Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '待办事项提醒',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            PendingTasksList(pendingTasks: _pendingTasks),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 1,
                    child: Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '最近活动记录',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            RecentActivitiesList(
                              recentActivities: _recentActivities,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
