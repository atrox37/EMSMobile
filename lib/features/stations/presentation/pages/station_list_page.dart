import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ems_mobile/l10n/app_localizations.dart';
import 'package:ems_mobile/core/widgets/common/states.dart';
import 'package:ems_mobile/app/router/app_router.dart';
import 'package:ems_mobile/features/stations/models/station.dart';
import '../providers/station_providers.dart';
import '../widgets/station_card.dart';

// 电站列表页
//
// 展示所有电站的列表，包括：
// - 搜索栏
// - 筛选和排序
// - 电站卡片（无图片，显示光伏功率、储能功率、今日充电量、今日放电量）
@RoutePage()
class StationListPage extends ConsumerStatefulWidget {
  const StationListPage({super.key, this.initialTabIndex});

  final int? initialTabIndex;

  @override
  ConsumerState<StationListPage> createState() => _StationListPageState();
}

class _StationListPageState extends ConsumerState<StationListPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final stations = ref.watch(stationListNotifierProvider);
    final listOrNull = stations.valueOrNull ?? const <Station>[];
    final countAll = listOrNull.length;
    final countRunning = listOrNull.where((s) => s.status == 'normal').length;
    final countAlarm = listOrNull.where((s) => s.status == 'alarm').length;
    final countFault = listOrNull.where((s) => s.status == 'fault').length;
    final countOffline = listOrNull.where((s) => s.status == 'offline').length;

    return DefaultTabController(
      length: 5,
      initialIndex: widget.initialTabIndex ?? 0, // 默认选择All状态，或使用传入的tab索引
      child: Scaffold(
        body: Column(
          children: [
            // 搜索栏（点击后跳转到搜索页；这里不直接输入）
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
              child: TextField(
                controller: _searchController,
                readOnly: true,
                showCursor: false,
                enableInteractiveSelection: false,
                onTap: () async {
                  final result = await context.pushRoute<String>(
                    StationSearchRoute(initialQuery: _searchQuery),
                  );
                  if (result == null) return;
                  setState(() {
                    _searchQuery = result;
                    _searchController.text = result;
                  });
                },
                decoration: InputDecoration(
                  hintText: l10n.stationNameOrDeviceSN,
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_searchQuery.isNotEmpty)
                        IconButton(
                          onPressed: () {
                            setState(() {
                              _searchQuery = '';
                              _searchController.clear();
                            });
                          },
                          icon: const Icon(Icons.close),
                        ),
                      const Padding(
                        padding: EdgeInsets.only(right: 8),
                        child: Icon(Icons.search),
                      ),
                    ],
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
            ),

            // 分类导航：All/Running/Alarm/Fault/Offline（支持左右滑动）
            Align(
              alignment: Alignment.centerLeft,
              child: TabBar(
                isScrollable: false,
                // tabAlignment: TabAlignment.center,
                // padding: const EdgeInsets.only(left: 14, right: 14),
                labelPadding: EdgeInsets.zero,
                dividerColor: Colors.transparent,
                labelColor: theme.colorScheme.secondary,
                unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
                labelStyle: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
                unselectedLabelStyle: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
                // ✅ 下划线指示器
                indicator: UnderlineTabIndicator(
                  borderSide: BorderSide(
                    color: theme.colorScheme.secondary,
                    width: 2.5,
                  ),
                  // insets: const EdgeInsets.only(bottom: 6),
                ),
                tabs: [
                  Tab(text: 'All($countAll)'),
                  Tab(text: 'Running($countRunning)'),
                  Tab(text: 'Alarm($countAlarm)'),
                  Tab(text: 'Fault($countFault)'),
                  Tab(text: 'Offline($countOffline)'),
                ],
              ),
            ),
            // ✅ TabBar 与内容区的分割线（你说的“下划线分割”）
            Divider(height: 1, thickness: 1, color: theme.colorScheme.outlineVariant),

            const SizedBox(height: 8),

            // 电站列表（按分类+搜索关键词过滤）
            // ✅ TabBarView 始终存在，确保与 TabBar 同步
            Expanded(
              child: TabBarView(
                children: [
                  _buildTabContent(stations, _StationCategory.all),
                  _buildTabContent(stations, _StationCategory.running),
                  _buildTabContent(stations, _StationCategory.alarm),
                  _buildTabContent(stations, _StationCategory.fault),
                  _buildTabContent(stations, _StationCategory.offline),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 构建每个 Tab 的内容，处理加载、错误和数据三种状态
  Widget _buildTabContent(AsyncValue<List<Station>> stations, _StationCategory category) {
    return stations.when(
      loading: () => const LoadingView(),
      error: (e, _) => ErrorView(
        message: e.toString(),
        onRetry: () => ref.read(stationListNotifierProvider.notifier).refresh(),
      ),
      data: (list) {
        return _StationListBody(
          stations: _filter(list, category: category, query: _searchQuery),
          onRefresh: () => ref.read(stationListNotifierProvider.notifier).refresh(),
        );
      },
    );
  }

  List<Station> _filter(
    List<Station> all, {
    required _StationCategory category,
    required String query,
  }) {
    final q = query.trim().toLowerCase();
    bool matchQuery(Station s) {
      if (q.isEmpty) return true;
      return s.name.toLowerCase().contains(q) ||
          (s.location ?? '').toLowerCase().contains(q);
    }

    bool matchCategory(Station s) {
      return switch (category) {
        _StationCategory.all => true,
        _StationCategory.running => s.status == 'normal',
        _StationCategory.alarm => s.status == 'alarm',
        _StationCategory.fault => s.status == 'fault',
        _StationCategory.offline => s.status == 'offline',
      };
    }

    return all.where((s) => matchQuery(s) && matchCategory(s)).toList(growable: false);
  }
}
enum _StationCategory { all, running, alarm, fault, offline }

class _StationListBody extends StatelessWidget {
  const _StationListBody({required this.stations, required this.onRefresh});
  final List<Station> stations;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (stations.isEmpty) {
      return EmptyView(message: l10n.empty);
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: stations.length,
        separatorBuilder: (context, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final station = stations[index];
          return StationCard(
            station: station,
            onTap: () => context.pushRoute(StationDetailRoute(id: station.id)),
          );
        },
      ),
    );
  }
}


