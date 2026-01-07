## Vue → Dart/Flutter/Riverpod 心智转化速查

本文件帮助你把 Vue 3（Composition API + Vue Router + Pinia）的开发心智，快速迁移到 Flutter + Riverpod + auto_route。

- 目标读者：会 JS/Vue 的同学，正在上手 Dart/Flutter。
- 风格：特性优先（feature-first），配合 Riverpod 做状态管理，auto_route 做路由。

### 1. 核心对照表
- 组件
  - Vue 单文件组件（SFC: `<template>/<script>/<style>`）
  - Flutter 单文件 Widget（`StatelessWidget`/`StatefulWidget`），样式直接用 `Theme`/`TextStyle`
- Props/Emits
  - Vue Props → Flutter 构造函数参数
  - Vue Emits → Flutter 回调参数（如 `onTap: () { ... }`）
- Slots
  - Vue Slot → Flutter 的 `child`/`builder` 传入子 Widget
- 响应式状态
  - Vue `ref`/`reactive` → Riverpod 的 `StateNotifier/Notifier` 或本地 `StatefulWidget + setState`
  - Vue `computed` → Riverpod 的 `Provider`（计算型）或在 `build()` 内即时计算
  - Vue `watch/watchEffect` → Riverpod `ref.listen(provider, (prev, next) { ... })`
- 路由
  - Vue Router → auto_route（声明式路由 + 守卫 + 嵌套路由）
- 全局状态
  - Pinia Store → Riverpod Provider（`ref.read(provider.notifier).action()`）
- HTTP/拦截器
  - Axios → Dio（`Interceptors`）
- 本地存储
  - localStorage / indexedDB → Hive（轻量 KV）
- 多语言
  - vue-i18n → Flutter gen_l10n（`AppLocalizations`）

### 2. 组件与模板
- Vue：模板 + 指令（`v-if/v-for/v-model`）
- Flutter：纯 Dart 代码组合 Widget
  - 条件渲染：`if (...) ... else ...` 或三元
  - 列表渲染：`ListView.builder`/`ListView.separated`
  - 表单双向：使用 `TextEditingController` + 回调更新，或 Riverpod 状态

示例（Vue → Flutter）

```vue
<!-- Vue：传入 props + emit 点击事件 -->
<DeviceCard :name="d.name" @click="onClick(d.id)" />
```

```dart
// Flutter：构造参数 + 回调
DeviceCard(
  name: d.name,
  onTap: () => context.pushRoute(DeviceDetailRoute(id: d.id)),
)
```

### 3. 响应式与状态（Vue → Riverpod）
- Vue 的 `ref/reactive` 对应 Riverpod 的 Provider 家族：
  - 读：`ref.watch(provider)`（会订阅变更）
  - 写：`ref.read(provider.notifier).action()`
- 异步状态：用 `AsyncValue<T>`，UI 用 `when(loading/error/data)` 渲染，等价于 Vue 中 `isLoading/error/data` 组合判断。

```dart
// Riverpod 的列表状态
final devices = ref.watch(deviceListNotifierProvider);
return devices.when(
  loading: () => const LoadingView(),
  error: (e, _) => ErrorView(message: e.toString()),
  data: (list) => ListView.builder(...),
);
```

### 4. 生命周期
- Vue：`onMounted/onUnmounted/onUpdated`
- Flutter：
  - `initState()` → onMounted
  - `dispose()` → onUnmounted
  - `didUpdateWidget()`/`didChangeDependencies()` → 数据/依赖变化时
  - Riverpod 中 Notifier 的 `build()` 可视作初始化时机（首帧拉取数据）

### 5. 路由（Vue Router → auto_route）
- 声明路由表、嵌套路由、守卫都很像：
  - Vue：`routes: [{ path: '/login', component: Login }, ...]`
  - Flutter：`AutoRoute(page: LoginRoute.page, path: '/login')`
  - 守卫：Vue Router `beforeEach` ≈ `AutoRouteGuard.onNavigation`

跳转
```dart
// Vue: router.push('/home')
// Flutter: 
context.replaceRoute(const HomeRoute());
// 或 Tab 场景：AutoTabsRouter.of(context).setActiveIndex(1);
```

### 6. Pinia Store → Riverpod Notifier
- Store state/getters/actions：
  - state → Notifier 的 `state`（或 `AsyncValue<T>`）
  - getters → 计算型 `Provider`
  - actions → Notifier 的方法（`login()`, `logout()`）

```dart
// 调用 action（类似 pinia 的 actions）
final ok = await ref.read(authNotifierProvider.notifier).login(user, pass);
```

### 7. 指令对照
- `v-if/v-else` → 条件表达式/`if` 组合 Widget
- `v-for` → `ListView.builder` / `map(...).toList()`
- `v-model` → `TextEditingController` + `onChanged`，或用 Riverpod 状态双向绑定
- `:class/:style` → Flutter 的 `TextStyle`、`BoxDecoration`、`Theme`
- 事件修饰（`@click.stop`）→ Flutter 无事件冒泡，用回调精准绑定

### 8. 网络与错误
- Axios 实例 + 拦截器 → `Dio(BaseOptions + Interceptors)`
- 错误处理：
  - Vue 常见 try/catch + 提示
  - Flutter 推荐 `Result<T>`（`success/failure`）或 `Either`，UI 用 `when()` 展示

```dart
final res = await repository.getDevices();
res.when(
  success: (list) => ...,
  failure: (e, s) => AppSnackBar.show(context, message: e.toString()),
);
```

### 9. 多语言与主题
- vue-i18n → `AppLocalizations.of(context)!`
- 主题（暗/亮）：
  - Vue：通过 CSS 变量/类名切换
  - Flutter：`ThemeMode` 切换（`ThemeMode.light/dark/system`）

### 10. 表单与校验
- Vuelidate/Vee-Validate → Flutter 表单：
  - `Form` + `GlobalKey<FormState>` + `TextFormField(validator: ...)`
  - 第三方库：`flutter_form_builder` 等

### 11. DevTools/调试
- Vue DevTools（组件树/状态） → Flutter DevTools（性能/内存/帧时间）
- Riverpod：`ref.listen`、日志打印、在 Provider 内部加 `Logger`

### 12. 典型页面套路（列表页）
1) Notifier 在 `build()` 拉取数据 → `AsyncValue<List<T>>`
2) 页面 `ref.watch(provider).when(...)` 显示
3) 下拉刷新 → 调用 `ref.read(provider.notifier).refresh()`
4) 点击项 → `context.pushRoute(DetailRoute(id: ...))`

### 13. 实战建议
- 先 UI，后状态：Flutter 的 Widget 组合非常高效，先把 UI 骨架写好，再接入 Provider
- 尽量 feature-first：按功能划分目录，减少跨层跳转
- 网络/错误统一：Dio + 拦截器 + `Result/Failure` 模型，UI 展示简单一致
- 尽量避免“全局单例乱用”：把依赖封在 Provider 里，通过 `ref.watch` 获取

---
参考：
- Flutter 官方文档：`https://flutter.dev/docs`
- Riverpod 文档：`https://riverpod.dev`
- auto_route：`https://pub.dev/packages/auto_route`
- Dio：`https://pub.dev/packages/dio`


