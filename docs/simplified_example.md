# 简化架构代码示例

## 简化后的设备模块实现

### 1. Model（合并 Entity + Model）

```dart
// lib/features/devices/models/device.dart
import 'package:json_annotation/json_annotation.dart';

part 'device.g.dart';

@JsonSerializable()
class Device {
  const Device({
    required this.id,
    required this.name,
    required this.isOnline,
    required this.signalStrength,
    this.lastSeen,
  });

  final String id;
  final String name;
  final bool isOnline;
  final int signalStrength;
  final DateTime? lastSeen;

  // JSON 序列化
  factory Device.fromJson(Map<String, dynamic> json) => _$DeviceFromJson(json);
  Map<String, dynamic> toJson() => _$DeviceToJson(this);

  // 业务方法可以直接在这里
  bool get isHealthy => signalStrength > 50;
  
  String get statusText => isOnline ? '在线' : '离线';
}
```

### 2. Service（合并 DataSource + Repository）

```dart
// lib/features/devices/services/device_service.dart
import 'package:ems_mobile/core/network/dio_client.dart';
import 'package:ems_mobile/core/result/result.dart';
import 'package:ems_mobile/features/devices/models/device.dart';

class DeviceService {
  DeviceService(this._dio);

  final DioClient _dio;

  /// 获取设备列表
  Future<Result<List<Device>>> getDevices() async {
    try {
      final response = await _dio.get('/devices');
      final list = (response.data as List)
          .map((e) => Device.fromJson(e as Map<String, dynamic>))
          .toList();
      return Result.success(list);
    } catch (e, s) {
      return Result.failure(e, s);
    }
  }

  /// 获取设备详情
  Future<Result<Device>> getDeviceDetail(String id) async {
    try {
      final response = await _dio.get('/devices/$id');
      final device = Device.fromJson(response.data as Map<String, dynamic>);
      return Result.success(device);
    } catch (e, s) {
      return Result.failure(e, s);
    }
  }
}
```

### 3. Provider（简化依赖）

```dart
// lib/features/devices/presentation/providers/device_providers.dart
import 'package:ems_mobile/core/network/dio_client.dart';
import 'package:ems_mobile/features/devices/models/device.dart';
import 'package:ems_mobile/features/devices/services/device_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'device_providers.g.dart';

@riverpod
DioClient dioClient(Ref ref) => DioClient();

@riverpod
DeviceService deviceService(Ref ref) => 
    DeviceService(ref.watch(dioClientProvider));

@riverpod
class DeviceListNotifier extends _$DeviceListNotifier {
  @override
  Future<List<Device>> build() async {
    final res = await ref.watch(deviceServiceProvider).getDevices();
    return res.when(
      success: (list) => list,
      failure: (e, s) => Future.error(e, s ?? StackTrace.current),
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await build());
  }
}

@riverpod
Future<Device> deviceDetail(Ref ref, String id) async {
  final res = await ref.watch(deviceServiceProvider).getDeviceDetail(id);
  return res.when(
    success: (device) => device,
    failure: (e, s) => Future.error(e, s ?? StackTrace.current),
  );
}
```

### 4. 页面（保持不变）

```dart
// lib/features/devices/presentation/pages/device_list_page.dart
import 'package:ems_mobile/core/widgets/common/states.dart';
import 'package:ems_mobile/features/devices/presentation/providers/device_providers.dart';
import 'package:ems_mobile/features/devices/presentation/widgets/device_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DeviceListPage extends ConsumerWidget {
  const DeviceListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final devices = ref.watch(deviceListNotifierProvider);
    
    return Scaffold(
      appBar: AppBar(title: const Text('设备列表')),
      body: devices.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          message: e.toString(),
          onRetry: () => ref.read(deviceListNotifierProvider.notifier).refresh(),
        ),
        data: (list) {
          if (list.isEmpty) return const EmptyView(message: '暂无设备');
          return RefreshIndicator(
            onRefresh: () => ref.read(deviceListNotifierProvider.notifier).refresh(),
            child: ListView.builder(
              itemCount: list.length,
              itemBuilder: (context, index) => DeviceCard(device: list[index]),
            ),
          );
        },
      ),
    );
  }
}
```

## 文件对比

### 简化前（8个文件）
```
devices/
├── domain/
│   ├── entities/device.dart                    (25行)
│   └── repositories/device_repository.dart     (12行)
├── data/
│   ├── models/device_model.dart                (56行)
│   ├── datasources/remote/device_remote_data_source.dart (29行)
│   └── repositories/device_repository_impl.dart (39行)
└── presentation/
    ├── providers/device_providers.dart          (57行)
    ├── widgets/device_card.dart
    └── pages/device_list_page.dart

总计：~218行代码，8个文件
```

### 简化后（5个文件）
```
devices/
├── models/device.dart                          (30行，合并 Entity + Model)
├── services/device_service.dart                (35行，合并 DataSource + Repository)
└── presentation/
    ├── providers/device_providers.dart         (45行，简化依赖)
    ├── widgets/device_card.dart
    └── pages/device_list_page.dart

总计：~110行代码，5个文件
```

**减少：50% 代码量，37.5% 文件数量**

## 优势总结

1. **更少的文件**：从 8 个减少到 5 个
2. **更少的代码**：减少约 50% 的样板代码
3. **更快的开发**：创建新功能更快
4. **更易维护**：文件结构更清晰
5. **保持质量**：仍然使用类型安全、错误处理、状态管理

## 何时需要回退到完整架构

如果未来遇到以下情况，可以考虑恢复完整架构：

1. **多数据源**：需要 API + 本地缓存 + 离线存储
2. **复杂业务逻辑**：需要独立的 UseCase 层
3. **团队扩大**：多人协作需要更严格的接口定义
4. **测试需求**：需要 Mock Repository 进行单元测试

但在那之前，简化架构更适合快速迭代！

