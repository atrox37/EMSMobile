# 快速参考：简化架构开发指南

## 创建新功能的步骤（简化版）

### 1. 创建 Model（1个文件）

```dart
// lib/features/[feature]/models/[feature].dart
import 'package:json_annotation/json_annotation.dart';

part '[feature].g.dart';

@JsonSerializable()
class FeatureModel {
  const FeatureModel({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;

  factory FeatureModel.fromJson(Map<String, dynamic> json) => 
      _$FeatureModelFromJson(json);
  Map<String, dynamic> toJson() => _$FeatureModelToJson(this);
}
```

### 2. 创建 Service（1个文件）

```dart
// lib/features/[feature]/services/[feature]_service.dart
import 'package:ems_mobile/core/network/dio_client.dart';
import 'package:ems_mobile/core/result/result.dart';
import 'package:ems_mobile/features/[feature]/models/[feature].dart';

class FeatureService {
  FeatureService(this._dio);
  final DioClient _dio;

  Future<Result<List<FeatureModel>>> getList() async {
    try {
      final response = await _dio.get('/features');
      final list = (response.data as List)
          .map((e) => FeatureModel.fromJson(e as Map<String, dynamic>))
          .toList();
      return Result.success(list);
    } catch (e, s) {
      return Result.failure(e, s);
    }
  }
}
```

### 3. 创建 Provider（1个文件）

```dart
// lib/features/[feature]/presentation/providers/[feature]_providers.dart
import 'package:ems_mobile/core/network/dio_client.dart';
import 'package:ems_mobile/features/[feature]/models/[feature].dart';
import 'package:ems_mobile/features/[feature]/services/[feature]_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part '[feature]_providers.g.dart';

@riverpod
DioClient dioClient(Ref ref) => DioClient();

@riverpod
FeatureService featureService(Ref ref) => 
    FeatureService(ref.watch(dioClientProvider));

@riverpod
class FeatureListNotifier extends _$FeatureListNotifier {
  @override
  Future<List<FeatureModel>> build() async {
    final res = await ref.watch(featureServiceProvider).getList();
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
```

### 4. 创建页面（1个文件）

```dart
// lib/features/[feature]/presentation/pages/[feature]_list_page.dart
import 'package:ems_mobile/core/widgets/common/states.dart';
import 'package:ems_mobile/features/[feature]/presentation/providers/[feature]_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FeatureListPage extends ConsumerWidget {
  const FeatureListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final features = ref.watch(featureListNotifierProvider);
    
    return Scaffold(
      appBar: AppBar(title: const Text('功能列表')),
      body: features.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          message: e.toString(),
          onRetry: () => ref.read(featureListNotifierProvider.notifier).refresh(),
        ),
        data: (list) {
          if (list.isEmpty) return const EmptyView(message: '暂无数据');
          return RefreshIndicator(
            onRefresh: () => ref.read(featureListNotifierProvider.notifier).refresh(),
            child: ListView.builder(
              itemCount: list.length,
              itemBuilder: (context, index) => ListTile(
                title: Text(list[index].name),
              ),
            ),
          );
        },
      ),
    );
  }
}
```

### 5. 运行代码生成

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

## 文件结构对比

### 完整架构（8个文件）
```
feature/
├── domain/
│   ├── entities/
│   └── repositories/
├── data/
│   ├── models/
│   ├── datasources/
│   └── repositories/
└── presentation/
    ├── providers/
    ├── widgets/
    └── pages/
```

### 简化架构（5个文件）
```
feature/
├── models/           # Model（合并 Entity + Model）
├── services/         # Service（合并 DataSource + Repository）
└── presentation/
    ├── providers/
    ├── widgets/
    └── pages/
```

## 常用模式

### 列表功能
- Model: `[Feature]Model`
- Service: `[Feature]Service.getList()`
- Provider: `[Feature]ListNotifier`
- Page: `[Feature]ListPage`

### 详情功能
- Service: `[Feature]Service.getDetail(id)`
- Provider: `[Feature]DetailProvider(id)` (family)
- Page: `[Feature]DetailPage`

### 搜索功能
- Service: `[Feature]Service.search(query)`
- Provider: `[Feature]SearchNotifier` (带 query 参数)
- Page: `[Feature]SearchPage`

## 代码生成命令

```bash
# 一次性生成
flutter pub run build_runner build --delete-conflicting-outputs

# 监听模式（推荐开发时使用）
flutter pub run build_runner watch --delete-conflicting-outputs
```

## 注意事项

1. **Model 使用 json_serializable**：需要添加 `part` 和运行代码生成
2. **Provider 使用 riverpod_annotation**：需要添加 `part` 和运行代码生成
3. **错误处理**：统一使用 `Result<T>` 包装
4. **状态管理**：使用 `AsyncValue.when()` 处理 loading/error/data
5. **依赖注入**：通过 Riverpod Provider 注入，不要直接 new

## 迁移现有功能

如果要将现有功能从完整架构迁移到简化架构：

1. **合并 Entity 和 Model**
   - 删除 `domain/entities/[feature].dart`
   - 在 `data/models/[feature]_model.dart` 中添加业务方法
   - 重命名为 `models/[feature].dart`

2. **合并 DataSource 和 Repository**
   - 删除 `data/datasources/` 和 `data/repositories/`
   - 创建 `services/[feature]_service.dart`
   - 将网络请求和业务逻辑合并

3. **更新 Provider**
   - 更新依赖注入
   - 直接调用 Service 而不是 Repository

4. **运行代码生成**
   - 确保所有 `.g.dart` 文件正确生成

## 总结

简化架构的核心原则：
- ✅ **更少的文件**：5个文件 vs 8个文件
- ✅ **更少的代码**：减少 50% 样板代码
- ✅ **更快的开发**：创建新功能更快
- ✅ **保持质量**：类型安全、错误处理、状态管理

**适合单人开发，快速迭代！**

