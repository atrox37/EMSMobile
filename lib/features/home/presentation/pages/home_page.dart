import 'dart:math' as math;

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:ems_mobile/core/widgets/common/states.dart';
import 'package:ems_mobile/app/router/app_router.dart';
import '../providers/home_providers.dart';

// 首页
//
// 展示所有电站的汇总数据，包括：
// - 今日节省费用、累计节省费用
// - 电站状态饼图（正常/离线/故障/告警）
// - 数据统计模块（实时功率、装机容量等）
@RoutePage()
class HomeTabPage extends ConsumerStatefulWidget {
  const HomeTabPage({super.key});

  @override
  ConsumerState<HomeTabPage> createState() => _HomeTabPageState();
}

enum _HomeTopPager { today, total }
enum _HomeChartTab { chargeDischarge, power }
enum _HomeRange { day, month, year, total }

class _HomeTabPageState extends ConsumerState<HomeTabPage> {
  final PageController _pageController = PageController();
  _HomeTopPager _topPager = _HomeTopPager.today;

  final PageController _chartPageController = PageController();
  _HomeChartTab _chartTab = _HomeChartTab.chargeDischarge;
  _HomeRange _range = _HomeRange.day;
  DateTime _anchor = DateTime.now();

  @override
  void dispose() {
    _pageController.dispose();
    _chartPageController.dispose();
    super.dispose();
  }

  void _shiftAnchor(int direction) {
    if (_range == _HomeRange.total) return;
    setState(() {
      _anchor = switch (_range) {
        _HomeRange.day => DateTime(_anchor.year, _anchor.month, _anchor.day + direction),
        _HomeRange.month => DateTime(_anchor.year, _anchor.month + direction, 1),
        _HomeRange.year => DateTime(_anchor.year + direction, 1, 1),
        _HomeRange.total => _anchor,
      };
    });
  }

  String _rangeLabel(_HomeRange r) => switch (r) {
        _HomeRange.day => 'Day',
        _HomeRange.month => 'Month',
        _HomeRange.year => 'Year',
        _HomeRange.total => 'Total',
      };

  String _tabLabel(_HomeChartTab k) => switch (k) {
        // 面向海外：更直观的“能量统计（英文）”
        _HomeChartTab.chargeDischarge => 'Energy Statistics',
        _HomeChartTab.power => 'Power Curve',
      };

  String _anchorText() {
    final d = _anchor;
    return switch (_range) {
      _HomeRange.day => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}',
      _HomeRange.month => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}',
      _HomeRange.year => d.year.toString().padLeft(4, '0'),
      _HomeRange.total => '',
    };
  }

  @override
  Widget build(BuildContext context) {
    final stats = ref.watch(homeStatsNotifierProvider);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => ref.read(homeStatsNotifierProvider.notifier).refresh(),
        child: stats.when(
          loading: () => const LoadingView(),
          error: (e, _) => ErrorView(
            message: e.toString(),
            onRetry: () => ref.read(homeStatsNotifierProvider.notifier).refresh(),
          ),
          data: (homeStats) {
            // 第二模块：状态映射为 运行/告警/故障/离线
            final running = homeStats.stationStatus.normal;
            final alarm = homeStats.stationStatus.alarm;
            final fault = homeStats.stationStatus.fault;
            final offline = homeStats.stationStatus.offline;
            final totalStations = running + alarm + fault + offline;

            // 顶部收益：你截图里是“当日收益(元)”，但项目现在面向国外，这里用 $。
            final todayRevenue = homeStats.todaySavings.toDouble();
            final totalRevenue = homeStats.totalSavings.toDouble();

            // 图表模拟数据（后续你接真实 API 时，可以替换这一层）
            final chartData = _mockChartData(range: _range, anchor: _anchor);

            // 第一模块：切换不止收益，发电/放电也同步切（去掉“充电”）
            // 这里先用示例数据占位，等你接真实接口时再替换
            const todayGenerationKwh = 107.1;
            const totalGenerationKwh = 98765.4;
            const todayDischargeKwh = 0.0;
            const totalDischargeKwh = 43210.0;

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                children: [
                  // 第一层：收益卡（左右滑动）
                  _RevenuePagerCard(
                    controller: _pageController,
                    active: _topPager,
                    onPageChanged: (idx) => setState(() {
                      _topPager = idx == 0 ? _HomeTopPager.today : _HomeTopPager.total;
                    }),
                    todayRevenue: todayRevenue,
                    totalRevenue: totalRevenue,
                    todayMetrics: [
                      _MiniMetric(
                        label: 'Today Generation',
                        value: '${todayGenerationKwh.toStringAsFixed(1)} kWh',
                      ),
                      _MiniMetric(
                        label: 'Today Discharge',
                        value: '${todayDischargeKwh.toStringAsFixed(0)} kWh',
                      ),
                    ],
                    totalMetrics: [
                      _MiniMetric(
                        label: 'Total Generation',
                        value: '${totalGenerationKwh.toStringAsFixed(1)} kWh',
                      ),
                      _MiniMetric(
                        label: 'Total Discharge',
                        value: '${totalDischargeKwh.toStringAsFixed(0)} kWh',
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // 第二层：电站信息卡（环形图 + 列表 + 统计）
                  _StationOverviewCard(
                    totalStations: totalStations,
                    running: running,
                    alarm: alarm,
                    fault: fault,
                    offline: offline,
                  ),

                  const SizedBox(height: 14),

                  // 第三层：图表模块
                  _ChartSectionCard(
                    range: _range,
                    tab: _chartTab,
                    chartController: _chartPageController,
                    tabLabel: _tabLabel,
                    rangeLabel: _rangeLabel,
                    anchorText: _anchorText(),
                    showDatePicker: _range != _HomeRange.total,
                    onTabChanged: (t) {
                      setState(() => _chartTab = t);
                      _chartPageController.animateToPage(
                        t.index,
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOut,
                      );
                    },
                    onChartPageChanged: (idx) => setState(() => _chartTab = _HomeChartTab.values[idx]),
                    onRangeChanged: (r) => setState(() => _range = r),
                    onPrev: () => _shiftAnchor(-1),
                    onNext: () => _shiftAnchor(1),
                    summaryTitle: switch (_range) {
                      _HomeRange.day => 'Today',
                      _HomeRange.month => 'This Month',
                      _HomeRange.year => 'This Year',
                      _HomeRange.total => 'Total',
                    },
                    onFullscreen: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => _ChartFullscreenPage(
                            chartData: chartData,
                            tab: _chartTab,
                          ),
                        ),
                      );
                    },
                    chartData: chartData,
                  ),

                  const SizedBox(height: 8),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _RevenuePagerCard extends StatelessWidget {
  const _RevenuePagerCard({
    required this.controller,
    required this.active,
    required this.onPageChanged,
    required this.todayRevenue,
    required this.totalRevenue,
    required this.todayMetrics,
    required this.totalMetrics,
  });

  final PageController controller;
  final _HomeTopPager active;
  final ValueChanged<int> onPageChanged;
  final double todayRevenue;
  final double totalRevenue;
  final List<_MiniMetric> todayMetrics;
  final List<_MiniMetric> totalMetrics;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        children: [
          // 让整个模块（收益 + 发电/放电）都可左右滑动
          SizedBox(
            height: 92 + 12 + 46, // 收益区 + 间距 + 指标区
            child: PageView(
              controller: controller,
              onPageChanged: onPageChanged,
              children: [
                _RevenueModulePage(
                  title: 'Today Revenue (\$)',
                  value: todayRevenue,
                  metrics: todayMetrics,
                ),
                _RevenueModulePage(
                  title: 'Total Revenue (\$)',
                  value: totalRevenue,
                  metrics: totalMetrics,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // 滑动指示点：放在发电量/放电量下面
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _PagerDot(active: active == _HomeTopPager.today),
              const SizedBox(width: 6),
              _PagerDot(active: active == _HomeTopPager.total),
            ],
          ),
        ],
      ),
    );
  }
}

class _RevenueModulePage extends StatelessWidget {
  const _RevenueModulePage({
    required this.title,
    required this.value,
    required this.metrics,
  });

  final String title;
  final double value;
  final List<_MiniMetric> metrics;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        SizedBox(
          height: 92,
          child: _RevenuePage(title: title, value: value),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _MiniMetricView(metric: metrics[0])),
            _VerticalDivider(color: theme.colorScheme.outlineVariant),
            Expanded(child: _MiniMetricView(metric: metrics[1])),
          ],
        ),
      ],
    );
  }
}

class _RevenuePage extends StatelessWidget {
  const _RevenuePage({
    required this.title,
    required this.value,
  });

  final String title;
  final double value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Stack(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                value.toStringAsFixed(2),
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PagerDot extends StatelessWidget {
  const _PagerDot({required this.active});
  final bool active;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: active ? 18 : 8,
      height: 6,
      decoration: BoxDecoration(
        color: active ? theme.colorScheme.secondary : theme.colorScheme.outlineVariant,
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}

class _MiniMetric {
  const _MiniMetric({required this.label, required this.value});
  final String label;
  final String value;
}

class _MiniMetricView extends StatelessWidget {
  const _MiniMetricView({required this.metric});
  final _MiniMetric metric;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            metric.label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          Text(
            metric.value,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _StationOverviewCard extends StatelessWidget {
  const _StationOverviewCard({
    required this.totalStations,
    required this.running,
    required this.alarm,
    required this.fault,
    required this.offline,
  });

  final int totalStations;
  final int running;
  final int alarm;
  final int fault;
  final int offline;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final data = <_ChartSlice>[
      if (running > 0) _ChartSlice('Running', running, const Color(0xFF18B99A)),
      if (alarm > 0) _ChartSlice('Alarm', alarm, const Color(0xFFFFB020)),
      if (fault > 0) _ChartSlice('Fault', fault, const Color(0xFFFF5A5F)),
      if (offline > 0) _ChartSlice('Offline', offline, const Color(0xFFBDBDBD)),
    ];

    return _CardShell(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 160,
                height: 160,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SfCircularChart(
                      margin: EdgeInsets.zero,
                      series: <DoughnutSeries<_ChartSlice, String>>[
                        DoughnutSeries<_ChartSlice, String>(
                          dataSource: data.isEmpty ? [_ChartSlice('Normal', 1, const Color(0xFF18B99A))] : data,
                          xValueMapper: (d, _) => d.label,
                          yValueMapper: (d, _) => d.value,
                          pointColorMapper: (d, _) => d.color,
                          innerRadius: '70%',
                          radius: '100%',
                          cornerStyle: CornerStyle.bothFlat,
                        ),
                      ],
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'All Stations',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$totalStations',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  children: [
                    _StatusRow(
                      label: 'Running',
                      value: running,
                      color: const Color(0xFF18B99A),
                      onTap: () {
                        // 跳转到station页面，选择Running状态（tab index 1）
                        context.pushRoute(
                          StationListRoute(initialTabIndex: 1),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    _StatusRow(
                      label: 'Alarm',
                      value: alarm,
                      color: const Color(0xFFFFB020),
                      onTap: () {
                        // 跳转到station页面，选择Alarm状态（tab index 2）
                        context.pushRoute(
                          StationListRoute(initialTabIndex: 2),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    _StatusRow(
                      label: 'Fault',
                      value: fault,
                      color: const Color(0xFFFF5A5F),
                      onTap: () {
                        // 跳转到station页面，选择Fault状态（tab index 3）
                        context.pushRoute(
                          StationListRoute(initialTabIndex: 3),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    _StatusRow(
                      label: 'Offline',
                      value: offline,
                      color: const Color(0xFFBDBDBD),
                      onTap: () {
                        // 跳转到station页面，选择Offline状态（tab index 4）
                        context.pushRoute(
                          StationListRoute(initialTabIndex: 4),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChartSlice {
  const _ChartSlice(this.label, this.value, this.color);
  final String label;
  final int value;
  final Color color;
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.label,
    required this.value,
    required this.color,
    required this.onTap,
  });
  final String label;
  final int value;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(999)),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.bodyMedium,
              ),
            ),
            Text(
              '$value',
              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(width: 6),
            Icon(Icons.chevron_right, size: 18, color: theme.colorScheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  const _VerticalDivider({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 34,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      color: color,
    );
  }
}

class _CardShell extends StatelessWidget {
  const _CardShell({required this.child, this.padding = const EdgeInsets.all(16)});
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _ChartSectionCard extends StatelessWidget {
  const _ChartSectionCard({
    required this.tab,
    required this.chartController,
    required this.range,
    required this.tabLabel,
    required this.rangeLabel,
    required this.anchorText,
    required this.showDatePicker,
    required this.onTabChanged,
    required this.onChartPageChanged,
    required this.onRangeChanged,
    required this.onPrev,
    required this.onNext,
    required this.summaryTitle,
    required this.onFullscreen,
    required this.chartData,
  });

  final _HomeChartTab tab;
  final PageController chartController;
  final _HomeRange range;
  final String Function(_HomeChartTab) tabLabel;
  final String Function(_HomeRange) rangeLabel;
  final String anchorText;
  final bool showDatePicker;
  final ValueChanged<_HomeChartTab> onTabChanged;
  final ValueChanged<int> onChartPageChanged;
  final ValueChanged<_HomeRange> onRangeChanged;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final String summaryTitle;
  final VoidCallback onFullscreen;
  final _HomeChartData chartData;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    List<Widget> legendForTab() {
      return switch (tab) {
        _HomeChartTab.chargeDischarge => const [
            _LegendDot(color: Color(0xFFFC8452), text: 'Charge (kWh)'),
            _LegendDot(color: Color(0xFF597EF7), text: 'Discharge (kWh)'),
          ],
        _HomeChartTab.power => const [
            _LegendDot(color: Color(0xFFEE6666), text: 'PV (kW)'),
            _LegendDot(color: Color(0xFF91CC75), text: 'ESS (kW)'),
            _LegendDot(color: Color(0xFFFFE58F), text: 'Diesel (kW)'),
          ],
      };
    }

    Widget tabText(_HomeChartTab t) {
      final selected = tab == t;
      return InkWell(
        onTap: () => onTabChanged(t),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Text(
            tabLabel(t),
            // Tab 文本：比总年月日更大
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: selected ? 18 : 16,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w400,
              color: selected ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    Widget rangeSegment(_HomeRange r) {
      final selected = range == r;
      return Expanded(
        child: InkWell(
          onTap: () => onRangeChanged(r),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            margin: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: selected ? theme.colorScheme.secondary.withValues(alpha: 0.16) : Colors.transparent,
              // 选中背景同样是“长方形（圆角）”，更贴合外层半高圆角
              borderRadius: BorderRadius.circular(18),
            ),
            alignment: Alignment.center,
            child: Text(
              rangeLabel(r),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: selected ? theme.colorScheme.secondary : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      );
    }

    return _CardShell(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 顶部：可滑动 Tab 行（可点击，也支持下面图表左右滑动）
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                tabText(_HomeChartTab.chargeDischarge),
                const SizedBox(width: 14),
                tabText(_HomeChartTab.power),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 时间范围：Day/Month/Year/Total（放在一个长方形里，均匀分布）
          Container(
            height: 40,
            decoration: BoxDecoration(
              // ✅ 更偏白的背景（用户反馈：不要太灰）
              color: theme.colorScheme.surface,
              // border-radius = 高度的一半
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: Row(
              children: [
                rangeSegment(_HomeRange.day),
                rangeSegment(_HomeRange.month),
                rangeSegment(_HomeRange.year),
                rangeSegment(_HomeRange.total),
              ],
            ),
          ),

          if (showDatePicker) ...[
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: onPrev,
                  icon: const Icon(Icons.chevron_left),
                  visualDensity: VisualDensity.compact,
                ),
                Text(
                  anchorText,
                  // 日期切换：稍微放大字体
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                IconButton(
                  onPressed: onNext,
                  icon: const Icon(Icons.chevron_right),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ],

          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      summaryTitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ...switch (tab) {
                      _HomeChartTab.chargeDischarge => [
                          Text('Charge: ${chartData.summaryCharge.toStringAsFixed(0)} kWh', style: theme.textTheme.bodyMedium),
                          const SizedBox(height: 2),
                          Text('Discharge: ${chartData.summaryDischarge.toStringAsFixed(0)} kWh', style: theme.textTheme.bodyMedium),
                          const SizedBox(height: 2),
                          Text('Revenue: \$${chartData.summaryRevenue.toStringAsFixed(2)}', style: theme.textTheme.bodyMedium),
                        ],
                      _HomeChartTab.power => [
                          Text('PV Peak: ${chartData.peakPvKw.toStringAsFixed(0)} kW', style: theme.textTheme.bodyMedium),
                          const SizedBox(height: 2),
                          Text('ESS Peak: ${chartData.peakEssKw.toStringAsFixed(0)} kW', style: theme.textTheme.bodyMedium),
                          const SizedBox(height: 2),
                          Text('Diesel Peak: ${chartData.peakDieselKw.toStringAsFixed(0)} kW', style: theme.textTheme.bodyMedium),
                        ],
                    },
                  ],
                ),
              ),
              // 放大按钮：与station首页样式一致
              Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: const Icon(Icons.fullscreen),
                  onPressed: onFullscreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 220,
            child: PageView(
              controller: chartController,
              onPageChanged: onChartPageChanged,
              children: [
                _HomeChartView(data: chartData, tab: _HomeChartTab.chargeDischarge),
                _HomeChartView(data: chartData, tab: _HomeChartTab.power),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: legendForTab(),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.text});
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(text, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

// 已改为可滑动 Tab 行，因此不再需要旧的 _SegmentButton

class _HomeChartPoint {
  const _HomeChartPoint(
    this.time, {
    required this.chargeKwh,
    required this.dischargeKwh,
    required this.pvKw,
    required this.essKw,
    required this.dieselKw,
    required this.selfSufficiency,
  });
  final DateTime time;
  final double chargeKwh;
  final double dischargeKwh;
  final double pvKw;
  final double essKw;
  final double dieselKw;
  final double selfSufficiency; // 0~100
}

class _HomeChartData {
  const _HomeChartData({
    required this.points,
    required this.summaryCharge,
    required this.summaryDischarge,
    required this.summaryRevenue,
    required this.peakPvKw,
    required this.peakEssKw,
    required this.peakDieselKw,
    required this.avgSelfSufficiency,
    required this.minSelfSufficiency,
    required this.maxSelfSufficiency,
  });
  final List<_HomeChartPoint> points;
  final double summaryCharge;
  final double summaryDischarge;
  final double summaryRevenue;
  final double peakPvKw;
  final double peakEssKw;
  final double peakDieselKw;
  final double avgSelfSufficiency;
  final double minSelfSufficiency;
  final double maxSelfSufficiency;
}

class _HomeChartView extends StatelessWidget {
  const _HomeChartView({required this.data, required this.tab});
  final _HomeChartData data;
  final _HomeChartTab tab;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // 单击图表显示：该点的时间 label + 各曲线数值（比 Tooltip 更贴合你的需求）
    final trackball = TrackballBehavior(
      enable: true,
      activationMode: ActivationMode.singleTap,
      tooltipDisplayMode: TrackballDisplayMode.groupAllPoints,
      markerSettings: const TrackballMarkerSettings(
        markerVisibility: TrackballVisibilityMode.visible,
      ),
    );

    final yAxis = switch (tab) {
      _HomeChartTab.chargeDischarge => NumericAxis(
          majorGridLines: MajorGridLines(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6)),
          labelStyle: theme.textTheme.bodySmall,
          title: AxisTitle(text: 'kWh', textStyle: theme.textTheme.bodySmall),
        ),
      _HomeChartTab.power => NumericAxis(
          majorGridLines: MajorGridLines(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6)),
          labelStyle: theme.textTheme.bodySmall,
          title: AxisTitle(text: 'kW', textStyle: theme.textTheme.bodySmall),
        ),
    };

    final series = switch (tab) {
      _HomeChartTab.chargeDischarge => <CartesianSeries<_HomeChartPoint, DateTime>>[
          // ✅ 同一根柱子：堆叠柱（充电在 0 上、放电在 0 下）
          StackedColumnSeries<_HomeChartPoint, DateTime>(
            name: 'Charge (kWh)',
            groupName: 'energy',
            dataSource: data.points,
            xValueMapper: (p, _) => p.time,
            yValueMapper: (p, _) => p.chargeKwh,
            color: const Color(0xFFFC8452),
            width: 0.8,
          ),
          StackedColumnSeries<_HomeChartPoint, DateTime>(
            name: 'Discharge (kWh)',
            groupName: 'energy',
            dataSource: data.points,
            xValueMapper: (p, _) => p.time,
            yValueMapper: (p, _) => p.dischargeKwh,
            color: const Color(0xFF597EF7),
            width: 0.8,
          ),
        ],
      _HomeChartTab.power => <CartesianSeries<_HomeChartPoint, DateTime>>[
          LineSeries<_HomeChartPoint, DateTime>(
            name: 'PV (kW)',
            dataSource: data.points,
            xValueMapper: (p, _) => p.time,
            yValueMapper: (p, _) => p.pvKw,
            color: const Color(0xFFEE6666),
            width: 2,
          ),
          LineSeries<_HomeChartPoint, DateTime>(
            name: 'ESS (kW)',
            dataSource: data.points,
            xValueMapper: (p, _) => p.time,
            yValueMapper: (p, _) => p.essKw,
            color: const Color(0xFF91CC75),
            width: 2,
          ),
          LineSeries<_HomeChartPoint, DateTime>(
            name: 'Diesel (kW)',
            dataSource: data.points,
            xValueMapper: (p, _) => p.time,
            yValueMapper: (p, _) => p.dieselKw,
            color: const Color(0xFFFFE58F),
            width: 2,
          ),
        ],
    };

    return SfCartesianChart(
      plotAreaBorderWidth: 0,
      margin: EdgeInsets.zero,
      legend: const Legend(isVisible: false),
      primaryXAxis: DateTimeAxis(
        majorGridLines: const MajorGridLines(width: 0),
        axisLine: AxisLine(color: theme.colorScheme.outlineVariant),
        labelStyle: theme.textTheme.bodySmall,
        desiredIntervals: 6,
      ),
      primaryYAxis: yAxis,
      trackballBehavior: trackball,
      series: series,
    );
  }
}

class _ChartFullscreenPage extends StatefulWidget {
  const _ChartFullscreenPage({
    required this.chartData,
    required this.tab,
  });
  final _HomeChartData chartData;
  final _HomeChartTab tab;

  @override
  State<_ChartFullscreenPage> createState() => _ChartFullscreenPageState();
}

class _ChartFullscreenPageState extends State<_ChartFullscreenPage> {
  @override
  void initState() {
    super.initState();
    // 进入页面时强制横屏
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  @override
  void dispose() {
    // 退出页面恢复竖屏
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: const Text('Chart'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: _HomeChartView(data: widget.chartData, tab: widget.tab),
        ),
      ),
    );
  }
}

_HomeChartData _mockChartData({
  required _HomeRange range,
  required DateTime anchor,
}) {
  final base = DateTime(anchor.year, anchor.month, anchor.day);
  int count;
  Duration step;

  switch (range) {
    case _HomeRange.day:
      // 更密：15 分钟一个点
      count = 96;
      step = const Duration(minutes: 15);
    case _HomeRange.month:
      // 更密：6 小时一个点
      count = 120;
      step = const Duration(hours: 6);
    case _HomeRange.year:
      // 更密：每 3 天一个点（更“随机”的年度波动）
      count = 104;
      step = const Duration(days: 3);
    case _HomeRange.total:
      count = 36;
      step = const Duration(days: 30);
  }

  // ✅ 更随机：稳定种子（同一天/同范围看到的图一致），但波动更自然
  final seed = base.millisecondsSinceEpoch ^ range.index;
  final rng = math.Random(seed);
  double noise(double scale) => (rng.nextDouble() * 2 - 1) * scale;

  // 简单平滑噪声：让数据“更随机但不突兀”
  double smooth(double prev, double target, double alpha) => prev * (1 - alpha) + target * alpha;

  final points = <_HomeChartPoint>[];
  double sumCharge = 0.0;
  double sumDischarge = 0.0;
  double peakPv = 0.0;
  double peakEss = 0.0;
  double peakDiesel = 0.0;
  double sumSelf = 0.0;
  double minSelf = 100.0;
  double maxSelf = 0.0;

  // 状态变量：用来做平滑的随机游走
  double chargeState = 40.0 + rng.nextDouble() * 30.0;
  double dischargeState = 35.0 + rng.nextDouble() * 25.0;
  double essState = 80.0 + rng.nextDouble() * 60.0;

  for (int i = 0; i < count; i++) {
    final t = base.add(step * i);
    // 0~1：用于“日内”变化。即使是 month/year/total，也保留少量周期性让图更像真实数据
    final phase = (i / count) * 2 * math.pi;
    final dailyShape = (math.sin(phase - math.pi / 2) + 1) / 2; // 0..1

    // ✅ 能量：同一根柱子，上正下负（放电为负数）
    // 让充/放电都有值，并且带随机波动 + 平滑
    final chargeTarget = (30.0 + 90.0 * dailyShape) + noise(18.0);
    final dischargeTarget = (25.0 + 80.0 * (1 - dailyShape)) + noise(16.0);
    chargeState = smooth(chargeState, chargeTarget.clamp(0.0, 180.0), 0.25);
    dischargeState = smooth(dischargeState, dischargeTarget.clamp(0.0, 160.0), 0.22);

    // 充电为正；放电为负（展示在 0 下）
    final charge = chargeState;
    final dischargeAbs = dischargeState;
    final discharge = -dischargeAbs;

    // ✅ 功率：更随机、点更多
    // PV：白天高，夜间低，并加噪声
    final pvBell = math.max(0.0, 1.0 - (dailyShape - 1.0).abs()); // 粗略“白天”
    final pv = (40.0 + 320.0 * dailyShape) + noise(35.0) + (pvBell * noise(25.0));

    // ESS：与能量变化相关 + 随机游走
    final essTarget = 80.0 + 120.0 * (0.6 * dailyShape + 0.4) + noise(40.0);
    essState = smooth(essState, essTarget.clamp(0.0, 260.0), 0.18);
    final ess = essState;

    // 柴发：偶尔介入，随机持续一段时间
    final dieselOn = rng.nextDouble() < (range == _HomeRange.day ? 0.05 : 0.03);
    final diesel = dieselOn ? (60.0 + rng.nextDouble() * 160.0) : math.max(0.0, noise(6.0));

    // 自给率：0~100（示例数据，带随机）
    final self = (50.0 + 45.0 * dailyShape + noise(10.0)).clamp(0.0, 100.0);

    points.add(
      _HomeChartPoint(
        t,
        chargeKwh: charge,
        dischargeKwh: discharge,
        pvKw: pv,
        essKw: ess,
        dieselKw: diesel,
        selfSufficiency: self,
      ),
    );
    sumCharge += charge;
    // 放电统计值取绝对值（用于文案展示/汇总）
    sumDischarge += dischargeAbs;
    if (pv > peakPv) peakPv = pv;
    if (ess > peakEss) peakEss = ess;
    if (diesel > peakDiesel) peakDiesel = diesel;
    sumSelf += self;
    if (self < minSelf) minSelf = self;
    if (self > maxSelf) maxSelf = self;
  }

  final revenue = (sumCharge - sumDischarge).abs() * 0.06;
  final avgSelf = points.isEmpty ? 0.0 : (sumSelf / points.length);
  return _HomeChartData(
    points: points,
    summaryCharge: sumCharge,
    summaryDischarge: sumDischarge,
    summaryRevenue: revenue,
    peakPvKw: peakPv,
    peakEssKw: peakEss,
    peakDieselKw: peakDiesel,
    avgSelfSufficiency: avgSelf,
    minSelfSufficiency: minSelf == 100.0 ? 0.0 : minSelf,
    maxSelfSufficiency: maxSelf,
  );
}

