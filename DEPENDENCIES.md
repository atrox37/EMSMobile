# EMS Mobile 项目依赖说明

本文档对 `pubspec.yaml` 中的运行时依赖与开发依赖做详细说明，帮助快速理解每个包的作用和常见使用场景。

## 运行时依赖

- **flutter / flutter_localizations**：Flutter 框架核心与官方本地化支持，提供多语言资源加载和日期/数字格式化等基础能力。
- **cupertino_icons**：苹果风格的图标集，补充 Material Icons 之外的 iOS 样式图标。
- **flutter_riverpod / riverpod / riverpod_annotation**：状态管理方案。`riverpod` 提供基础 Provider API，`flutter_riverpod` 负责与 Flutter 组件树集成，`riverpod_annotation` 用于注解驱动的 Provider 代码生成（与 `riverpod_generator` 配合减少手写样板）。
- **auto_route**：声明式路由/导航框架，可通过注解定义路由表，支持嵌套路由、守卫、深链等，并生成类型安全的导航代码。
- **dio**：功能丰富的 HTTP 客户端，支持拦截器、全局配置、取消请求、超时、下载/上传进度回调等，用于与后端接口通信。
- **freezed_annotation / json_annotation**：不可变数据类与 JSON 序列化注解。配合生成器（`freezed`、`json_serializable`）可自动生成数据模型、拷贝方法、等值比较和序列化逻辑。
- **hive / hive_flutter**：轻量级本地键值数据库；`hive_flutter` 提供与 Flutter 生命周期的便捷集成（如初始化、适配器注册），适合持久化配置、缓存等。
- **path_provider**：提供平台无关的本地存储路径（文档目录、缓存目录等），通常与 Hive 或文件缓存配合使用。
- **logger**：结构化日志工具，支持分级别输出和自定义格式，便于开发调试。
- **permission_handler**：跨平台权限申请与状态查询（相机、存储、位置等），封装平台差异化的权限流程。
- **intl**：国际化与本地化工具包，提供日期、数字、货币格式化和多语言文本处理能力。

## 开发依赖

- **flutter_test**：Flutter 官方测试框架，提供组件测试与单元测试工具。
- **flutter_lints**：官方推荐的代码规范规则集合，帮助保持一致的代码质量。
- **build_runner**：统一的代码生成执行器，驱动各类基于注解的生成任务。
- **riverpod_generator**：为 Riverpod 注解生成 Provider 相关样板代码，减少手写。
- **auto_route_generator**：根据路由注解生成类型安全的路由表和导航辅助代码。
- **freezed**：读取 `freezed_annotation` 注解生成不可变数据类及配套方法。
- **json_serializable**：读取 `json_annotation` 注解生成 JSON 序列化/反序列化逻辑。

## 典型组合用法（示例思路）

- **网络数据模型**：`dio` 请求 → 返回 JSON → 使用 `json_serializable` + `freezed` 生成的模型解析并保持不可变。
- **状态管理**：使用 `riverpod_annotation` 定义 Provider → 由 `riverpod_generator` 生成代码 → 在 UI 里通过 `flutter_riverpod` 读取/订阅。
- **路由导航**：使用 `auto_route` 注解定义页面路由 → `auto_route_generator` 生成导航器 → 通过生成的强类型方法进行跳转。
- **本地存储与权限**：调用 `permission_handler` 获取存储/相机等权限 → 使用 `path_provider` 获取路径 → 通过 `hive`/`hive_flutter` 写入持久化数据或缓存。

如需补充具体文件/代码中的用例，可告知我检索对应实现。 
