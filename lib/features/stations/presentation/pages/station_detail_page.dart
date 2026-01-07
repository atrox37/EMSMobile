import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ems_mobile/l10n/app_localizations.dart';
import 'package:ems_mobile/core/widgets/common/states.dart';
import '../providers/station_providers.dart';
import 'station_overview_page.dart';
import 'station_devices_page.dart';
import 'station_introduction_page.dart';

// 电站详情页
//
// 使用 AutoTabsRouter 实现三个 Tab：
// - Overview（概述）：系统图、实时数据、收益信息、曲线分析
// - Devices（设备）：设备列表卡片
// - Introduction（简介）：电站基本信息、业主信息、其他信息
@RoutePage()
class StationDetailPage extends ConsumerWidget {
  const StationDetailPage({
    super.key,
    @pathParam required this.id,
  });

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final station = ref.watch(stationDetailProvider(id));

    return station.when(
      loading: () => Scaffold(
        appBar: AppBar(title: Text(l10n.stationDetail)),
        body: const LoadingView(),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: Text(l10n.stationDetail)),
        body: ErrorView(
          message: e.toString(),
          onRetry: () => ref.refresh(stationDetailProvider(id)),
        ),
      ),
      data: (stationData) => DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: AppBar(
            title: Text(stationData.name),
            bottom: TabBar(
              tabs: [
                Tab(text: l10n.overview),
                Tab(text: l10n.devices),
                Tab(text: l10n.introduction),
              ],
              indicatorColor: theme.colorScheme.secondary,
              labelColor: theme.colorScheme.secondary,
              labelPadding: EdgeInsets.zero,
              labelStyle: theme.textTheme.titleLarge?.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
              unselectedLabelStyle: theme.textTheme.titleLarge?.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          body: TabBarView(
            children: [
              StationOverviewPage(station: stationData),
              StationDevicesPage(stationId: id),
              StationIntroductionPage(station: stationData),
            ],
          ),
        ),
      ),
    );
  }
}

