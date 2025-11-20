# 衡丰光伏电站智能管理系统

**HF PV Smart Management System**

## 项目简介

衡丰光伏电站智能管理系统是一款基于 **Flutter** 开发的开源跨平台应用，专为光伏电站提供全面的监控、管理和数据分析解决方案。该系统集成了电站信息管理、发电数据统计、电价配置和结算记录管理等核心功能，帮助电站运营人员实现高效管理并优化发电收益。

## 功能特性

### 核心模块

- **首页仪表盘**：实时展示电站关键运营指标，包括总装机容量、实时发电量、累计发电量、发电效率等；
- **电站管理**：支持电站基本信息的录入、编辑、查询和批量导入导出；
- **发电管理**：详细记录每日发电数据，支持多维度查询分析和报表导出；
- **电价配置**：灵活设置不同用电类型和时段的电价标准，支持批量配置；
- **结算记录**：完整管理电站结算流程，自动计算收益并生成结算报表。

### 技术亮点

- **跨平台兼容**：基于 Flutter 框架开发，同时支持 Windows、Android 等多平台运行；
- **离线数据存储**：采用 Hive 数据库实现高效本地数据持久化，确保数据安全；
- **直观数据可视化**：丰富的图表展示功能，帮助用户快速理解数据趋势；
- **Excel 集成**：支持 Excel 格式的数据导入导出，方便与现有系统集成；
- **响应式设计**：自适应不同屏幕尺寸，提供一致的用户体验。

## 技术栈

- **前端框架**：Flutter 3.x + Dart
- **数据存储**：Hive NoSQL 数据库
- **UI 组件**：Material Design
- **数据处理**：Excel 处理库（支持 .xlsx 格式）
- **构建工具**：Flutter CLI

## 快速开始

### 环境要求

- Flutter 3.0+ SDK
- Dart 2.17+
- Android Studio / Visual Studio Code
- 对应平台的开发工具链（Android SDK / Windows SDK）

### 开发环境搭建

1. **安装 Flutter**

   - 访问 [Flutter 官网](https://flutter.dev/) 下载并安装 Flutter SDK；
   - 按照官方指南配置环境变量；
   - 运行 `flutter doctor` 确保环境配置正确。

2. **克隆项目**

   运行

   ```bash
   git clone https://github.com/yourusername/hf_pv_smart_management_system.git
   cd hf_pv_smart_management_system
   ```

3. **安装依赖**

   运行

   ```bash
   flutter pub get
   ```

4. **运行应用**

   - Windows 平台：

     运行

     ```bash
     flutter run -d windows
     ```

### 构建发布版本

- Windows 平台构建：

  运行

  ```bash
  flutter build windows --release
  ```

### 生成安装包

- Windows：使用 NSIS 工具打包安装程序；

## 使用指南

### 基本操作流程

#### 电站信息管理

1. 导航至「电站管理」模块；
2. 点击「添加电站」按钮录入新电站信息；
3. 使用「导入」功能批量添加多个电站；
4. 通过搜索功能快速查找特定电站。

#### 发电数据录入与分析

1. 进入「发电管理」页面；
2. 录入每日发电数据或导入历史数据；
3. 使用日期筛选器查看特定时间段的数据统计；
4. 导出报表用于进一步分析。

#### 电价配置

1. 在「电价配置」页面设置不同用电类型的价格；
2. 支持按时间段差异化定价；
3. 导入标准电价配置模板。

#### 结算管理

1. 进入「结算记录」模块；
2. 系统根据发电数据和电价自动计算结算金额；
3. 生成并导出结算报表。

## 项目结构

```plaintext
hf_pv_smart_management_system/
├── lib/                     # 主源码目录
│   ├── assets/              # 静态资源文件
│   │   └── templates/       # Excel 导入导出模板
│   ├── components/          # 可复用组件
│   ├── models/              # 数据模型类
│   ├── pages/               # 页面组件
│   ├── services/            # 业务逻辑层
│   ├── utils/               # 工具函数
│   └── widgets/             # 自定义 UI 组件
├── build/                   # 构建输出目录
├── packaging/               # 打包相关文件
│   └── windows/             # Windows 安装脚本
├── windows/                 # Windows 平台特定代码
├── android/                 # Android 平台特定代码
└── test/                    # 测试代码
```

## 数据结构

系统主要管理以下数据实体：

- **电站信息**：包含电站基本信息、装机容量、地理位置等；
- **发电数据**：记录每日发电量、发电时长、设备状态等；
- **电价配置**：定义不同用电类型和时段的价格标准；
- **结算记录**：存储结算周期、金额、状态等信息。

## 许可证

本项目采用 **MIT License** 开源协议。详见 [LICENSE](https://www.doubao.com/chat/LICENSE) 文件。

## 贡献指南

我们非常欢迎社区贡献！如果您有兴趣参与本项目，请按照以下步骤：

1. Fork 本仓库；
2. 创建您的特性分支（`git checkout -b feature/amazing-feature`）；
3. 提交您的更改（`git commit -m 'Add some amazing feature'`）；
4. 推送到分支（`git push origin feature/amazing-feature`）；
5. 开启一个 Pull Request。

### 代码规范

- 遵循 Flutter 官方代码风格指南；
- 使用中文编写代码注释和文档；
- 确保测试覆盖率；
- 遵循语义化版本控制。

## 问题反馈

如果您在使用过程中遇到任何问题或有功能建议，请通过以下方式反馈：

- GitHub Issues：[提交问题](https://github.com/yourusername/hf_pv_smart_management_system/issues)
- 技术交流邮箱：your_email@example.com

## 项目维护

- **维护团队**：[团队名称 / 个人]

- 主要贡献者：

  - [贡献者 1] - [主要贡献]
  - [贡献者 2] - [主要贡献]

## 致谢

感谢所有为本项目做出贡献的开发者和用户！

© 2024 衡丰光伏电站智能管理系统
