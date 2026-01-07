# EMS IoT 移动端（Flutter Feature-First Scaffold）

面向生产的 IoT 移动端基础工程，采用「特性优先（feature-first）」的目录结构 + Riverpod（代码生成）+ auto_route + Dio。内置登录/鉴权、设备列表/详情（模拟 API）、主题与语言设置、路由守卫、Android/iOS 权限示例与多环境构建（flavors）。

## 技术栈
- Feature-first（按功能组织，适度使用 repository；已移除 usecase 过度分层）
- Riverpod（StateNotifier/AsyncNotifier + 代码生成）
- auto_route（路由与守卫）
- Dio（网络、拦截器、错误封装）
- Hive（本地存储：token/主题/语言）
- intl + flutter_localizations（本地化基础能力；当前仅保留 English）

## 架构说明

### 当前架构（Clean Architecture）
项目当前采用完整的 Clean Architecture 三层架构：
- **Domain 层**：Entities + Repository 接口
- **Data 层**：Models + DataSource + Repository 实现
- **Presentation 层**：Pages + Providers + Widgets

### 架构选择建议

**当前架构适合：**
- ✅ 团队开发（≥3人）
- ✅ 需要多数据源（API + 本地缓存）
- ✅ 需要严格的测试覆盖
- ✅ 长期维护的大型项目

**简化架构适合（推荐单人开发）：**
- ✅ 单人/小团队开发
- ✅ 快速迭代和原型开发
- ✅ 数据源相对简单
- ✅ 优先考虑开发效率

**简化方案：**
- 合并 Entity 和 Model（只保留 Model）
- 合并 DataSource 和 Repository（只保留 Service）
- 减少 30-40% 的文件数量
- 保持代码质量（Riverpod、类型安全、错误处理）

详细说明请参考：[架构简化方案](./docs/architecture_simplification.md)

## 目录结构（关键路径）
```
lib/
  app/
    app.dart                 // 顶层 App（MaterialApp.router、主题与本地化）
    router/app_router.dart   // auto_route 配置 + 守卫 + 页面示例
  core/
    network/dio_client.dart
    network/interceptors.dart
    result/result.dart
    error/failures.dart
    widgets/common/          // Loading/Error/Empty/AppSnackBar
  features/
    auth/
      data/                 // 远程/本地数据源与仓库实现
      domain/               // 仅保留 entities 与 repository 接口（已移除 usecases）
      presentation/         // providers
    devices/
      data/                 // 远程数据源与仓库实现
      domain/               // 仅保留 entities 与 repository 接口（已移除 usecases）
      presentation/         // providers 与 widgets
    settings/
      presentation/         // providers
  l10n/
    app_en.arb               // 本地化文案（当前只保留 English）
assets/
  images/                    // 页面图片/原型图等（png/jpg/webp）
  icons/                     // 图标（建议 svg/png）
  illustrations/             // 插画/品牌图（如登录页背景）
```

## 依赖安装
```bash
flutter pub get
```

## 代码生成（Riverpod、auto_route、Freezed）
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

若遇到 Windows 批处理确认提示，请在 PowerShell 中执行上方命令。

## 运行
```bash
flutter run -d <device>
```

## Android 多环境（flavors）
已在 `android/app/build.gradle.kts` 中配置：
- 维度：`env`
- Flavors：`dev`（.dev）、`staging`（.staging）、`prod`

示例（开发环境）：
```bash
flutter run --flavor dev -t lib/main.dart
```

## Android 权限与适配
- 权限：INTERNET / ACCESS_FINE_LOCATION / ACCESS_COARSE_LOCATION / BLUETOOTH_SCAN / BLUETOOTH_CONNECT（以及旧版 BLUETOOTH/ADMIN）
- `android: supportsRtl="true"`
- System UI 随主题切换（见 `app/app.dart` 中 SystemUiOverlayStyle 处理）

## iOS 权限与设置
- `Info.plist` 已示例：`NSBluetoothAlwaysUsageDescription`、`NSLocationWhenInUseUsageDescription`、`NSCameraUsageDescription`、`NSAppTransportSecurity`
- 多语言本地化字符串：`ios/Runner/en.lproj/InfoPlist.strings`、`ios/Runner/zh-Hans.lproj/InfoPlist.strings`
- Bundle ID 使用 `com.example.ems_mobile`（可在 Xcode 中按需修改）

## 路由与页面
- 路由文件：`lib/app/router/app_router.dart`
- 页面：Login / Home（底部导航：设备/设置）/ DeviceList / DeviceDetail / Settings
- 守卫：未登录跳转 `LoginRoute`

生成命令：见上文 build_runner 命令。

## 变更记录（开发说明）
- 已清除 **全局** 软键盘相关处理：不再在 `MaterialApp.builder` 中做“点空白收起键盘/键盘隐藏自动 unfocus”等行为（见 `lib/app/app.dart`）。
- 已清除登录页中与软键盘/输入框联动相关的代码（如 FocusNode、回车切换焦点等）。

## Provider（示例）
- Auth：`AuthNotifier`（登录/登出/Token 持久化）
- Devices：`DeviceListNotifier`（列表）/ `DeviceDetailNotifier`（详情，带参 family）
- Settings：当前只保留用户信息/退出登录（已移除主题/语言切换）

## 静态资源（图片/图标）放哪里？
- **推荐放置**：`assets/images/`、`assets/icons/`、`assets/illustrations/`
- **使用方式**：

```dart
Image.asset('assets/images/login_mock.png');
```

## 网络层（示例）
- `DioClient`：BaseOptions、超时、JSON
- `LoggingInterceptor`：请求/响应/错误日志
- `Result<T>`/`Failure`：错误封装（freezed）

## 本地化
放置于 `lib/l10n/`，使用 Flutter `gen_l10n` 生成 `AppLocalizations`，在 `app/app.dart` 中接入。

## 扩展建议
- 实时：WebSocket / MQTT（可在 `core/network/` 下新增客户端封装与 Stream Provider）
- 设备绑定/配网：加入蓝牙/SoftAP/扫码模块（使用 `permission_handler` 与平台 API）
- OTA 升级：下载管理器 + 校验/回滚策略
- 告警/日志/分享：按 feature 划分子模块与路由
- 数据图表：`syncfusion_flutter_charts` 或 `fl_chart`（分层放置 data/domain/presentation）
- 安全与混淆：启用 Proguard/Minify、iOS Bitcode/符号；敏感信息加密存储
- CI/CD：GitHub Actions/CodeMagic，分 flavor 构建与分发，加入 `flutter test`、`analyze`

---
更多请参考 Flutter 官方文档：<https://flutter.dev/docs>。
