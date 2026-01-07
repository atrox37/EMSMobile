import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

/// 站点概览 - 曲线分析（复用“首页第三部分”的样式/交互）
///
/// 说明：
/// - 这里使用 mock 数据，后续接入真实接口时只要替换 `_mockChartData` 即可。
enum StationChartInitialTab { energy, power }

class StationChartSectionCard extends StatefulWidget {
  const StationChartSectionCard({
    super.key,
    this.initialTab = StationChartInitialTab.energy,
    this.showTabSwitcher = true,
  });

  /// 默认展示的曲线类型
  final StationChartInitialTab initialTab;

  /// 是否展示顶部的 Tab 切换（Energy Statistics / Power Curve）
  ///
  /// - Overview：true（允许切换）
  /// - Device 展开区：false（各自固定一个曲线）
  final bool showTabSwitcher;

  @override
  State<StationChartSectionCard> createState() => _StationChartSectionCardState();
}

enum _StationChartTab { chargeDischarge, power }
enum _StationRange { day, month, year, total }

class _StationChartSectionCardState extends State<StationChartSectionCard> {
  final PageController _chartPageController = PageController();
  _StationChartTab _tab = _StationChartTab.chargeDischarge;
  _StationRange _range = _StationRange.day;
  DateTime _anchor = DateTime.now();

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab == StationChartInitialTab.power
        ? _StationChartTab.power
        : _StationChartTab.chargeDischarge;
    // 设置初始页面为Energy Statistics（chargeDischarge）
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _chartPageController.jumpToPage(0);
    });
  }

  @override
  void dispose() {
    _chartPageController.dispose();
    super.dispose();
  }

  void _shiftAnchor(int direction) {
    if (_range == _StationRange.total) return;
    setState(() {
      _anchor = switch (_range) {
        _StationRange.day => DateTime(_anchor.year, _anchor.month, _anchor.day + direction),
        _StationRange.month => DateTime(_anchor.year, _anchor.month + direction, 1),
        _StationRange.year => DateTime(_anchor.year + direction, 1, 1),
        _StationRange.total => _anchor,
      };
    });
  }

  String _rangeLabel(_StationRange r) => switch (r) {
        _StationRange.day => 'Day',
        _StationRange.month => 'Month',
        _StationRange.year => 'Year',
        _StationRange.total => 'Total',
      };

  String _tabLabel(_StationChartTab t) => switch (t) {
        _StationChartTab.chargeDischarge => 'Energy Statistics',
        _StationChartTab.power => 'Power Curve',
      };

  String _anchorText() {
    final d = _anchor;
    return switch (_range) {
      _StationRange.day => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}',
      _StationRange.month => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}',
      _StationRange.year => d.year.toString().padLeft(4, '0'),
      _StationRange.total => '',
    };
  }

  @override
  Widget build(BuildContext context) {
    final data = _mockChartData(range: _range, anchor: _anchor);

    return _ChartSectionCard(
      tab: _tab,
      chartController: _chartPageController,
      range: _range,
      tabLabel: _tabLabel,
      rangeLabel: _rangeLabel,
      anchorText: _anchorText(),
      showDatePicker: _range != _StationRange.total,
      showTabSwitcher: widget.showTabSwitcher,
      onTabChanged: (t) {
        setState(() => _tab = t);
        _chartPageController.animateToPage(
          t.index,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      },
      onChartPageChanged: (idx) => setState(() => _tab = _StationChartTab.values[idx]),
      onRangeChanged: (r) => setState(() => _range = r),
      onPrev: () => _shiftAnchor(-1),
      onNext: () => _shiftAnchor(1),
      summaryTitle: switch (_range) {
        _StationRange.day => 'Today',
        _StationRange.month => 'This Month',
        _StationRange.year => 'This Year',
        _StationRange.total => 'Total',
      },
      onFullscreen: () async {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => _ChartFullscreenPage(chartData: data, tab: _tab),
          ),
        );
      },
      chartData: data,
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
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 16,
            offset: Offset(0, 6),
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
    required this.showTabSwitcher,
    required this.onTabChanged,
    required this.onChartPageChanged,
    required this.onRangeChanged,
    required this.onPrev,
    required this.onNext,
    required this.summaryTitle,
    required this.onFullscreen,
    required this.chartData,
  });

  final _StationChartTab tab;
  final PageController chartController;
  final _StationRange range;
  final String Function(_StationChartTab) tabLabel;
  final String Function(_StationRange) rangeLabel;
  final String anchorText;
  final bool showDatePicker;
  final bool showTabSwitcher;
  final ValueChanged<_StationChartTab> onTabChanged;
  final ValueChanged<int> onChartPageChanged;
  final ValueChanged<_StationRange> onRangeChanged;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final String summaryTitle;
  final VoidCallback onFullscreen;
  final _StationChartData chartData;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    List<Widget> legendForTab() {
      return switch (tab) {
        _StationChartTab.chargeDischarge => const [
            _LegendDot(color: Color(0xFFFC8452), text: 'Charge (kWh)'),
            _LegendDot(color: Color(0xFF597EF7), text: 'Discharge (kWh)'),
          ],
        _StationChartTab.power => const [
            _LegendDot(color: Color(0xFFEE6666), text: 'PV (kW)'),
            _LegendDot(color: Color(0xFF91CC75), text: 'ESS (kW)'),
            _LegendDot(color: Color(0xFFFFE58F), text: 'Diesel (kW)'),
          ],
      };
    }

    Widget tabText(_StationChartTab t) {
      final selected = tab == t;
      return InkWell(
        onTap: () => onTabChanged(t),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Text(
            tabLabel(t),
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: selected ? 18 : 16,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w400,
              color: selected ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    Widget rangeSegment(_StationRange r) {
      final selected = range == r;
      return Expanded(
        child: InkWell(
          onTap: () => onRangeChanged(r),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            margin: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: selected ? theme.colorScheme.secondary.withValues(alpha: 0.16) : Colors.transparent,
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
          // 顶部：Tab 切换（可选）
          if (showTabSwitcher) ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  tabText(_StationChartTab.chargeDischarge),
                  const SizedBox(width: 14),
                  tabText(_StationChartTab.power),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // 时间范围：Day/Month/Year/Total（圆角=高度一半）
          Container(
            height: 40,
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: Row(
              children: [
                rangeSegment(_StationRange.day),
                rangeSegment(_StationRange.month),
                rangeSegment(_StationRange.year),
                rangeSegment(_StationRange.total),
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
                      _StationChartTab.chargeDischarge => [
                          Text('Charge: ${chartData.summaryCharge.toStringAsFixed(0)} kWh', style: theme.textTheme.bodyMedium),
                          const SizedBox(height: 2),
                          Text('Discharge: ${chartData.summaryDischarge.toStringAsFixed(0)} kWh', style: theme.textTheme.bodyMedium),
                          const SizedBox(height: 2),
                          Text('Revenue: \$${chartData.summaryRevenue.toStringAsFixed(2)}', style: theme.textTheme.bodyMedium),
                        ],
                      _StationChartTab.power => [
                          Text('PV Peak: ${chartData.peakPvKw.toStringAsFixed(0)} kW', style: theme.textTheme.bodyMedium),
                          const SizedBox(height: 2),
                          Text('ESS Peak: ${chartData.peakEssKw.toStringAsFixed(0)} kW', style: theme.textTheme.bodyMedium),
                          const SizedBox(height: 2),
                          Text('Diesel Peak: ${chartData.peakDieselKw.toStringAsFixed(0)} kW', style: theme.textTheme.bodyMedium),
                        ],
                    },
                    const SizedBox(height: 10),
                    Wrap(spacing: 10, runSpacing: 6, children: legendForTab()),
                  ],
                ),
              ),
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

          const SizedBox(height: 10),
          SizedBox(
            height: 220,
            child: PageView(
              controller: chartController,
              onPageChanged: onChartPageChanged,
              children: [
                _StationChartView(data: chartData, tab: _StationChartTab.chargeDischarge),
                _StationChartView(data: chartData, tab: _StationChartTab.power),
              ],
            ),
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
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(999))),
        const SizedBox(width: 6),
        Text(text, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      ],
    );
  }
}

class _StationChartPoint {
  const _StationChartPoint(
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
  final double selfSufficiency;
}

class _StationChartData {
  const _StationChartData({
    required this.points,
    required this.summaryCharge,
    required this.summaryDischarge,
    required this.summaryRevenue,
    required this.peakPvKw,
    required this.peakEssKw,
    required this.peakDieselKw,
  });
  final List<_StationChartPoint> points;
  final double summaryCharge;
  final double summaryDischarge;
  final double summaryRevenue;
  final double peakPvKw;
  final double peakEssKw;
  final double peakDieselKw;
}

class _StationChartView extends StatelessWidget {
  const _StationChartView({required this.data, required this.tab});
  final _StationChartData data;
  final _StationChartTab tab;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final trackball = TrackballBehavior(
      enable: true,
      activationMode: ActivationMode.singleTap,
      tooltipDisplayMode: TrackballDisplayMode.groupAllPoints,
      markerSettings: const TrackballMarkerSettings(markerVisibility: TrackballVisibilityMode.visible),
    );

    final yAxis = switch (tab) {
      _StationChartTab.chargeDischarge => NumericAxis(
          majorGridLines: MajorGridLines(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6)),
          labelStyle: theme.textTheme.bodySmall,
          title: AxisTitle(text: 'kWh', textStyle: theme.textTheme.bodySmall),
        ),
      _StationChartTab.power => NumericAxis(
          majorGridLines: MajorGridLines(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6)),
          labelStyle: theme.textTheme.bodySmall,
          title: AxisTitle(text: 'kW', textStyle: theme.textTheme.bodySmall),
        ),
    };

    final series = switch (tab) {
      _StationChartTab.chargeDischarge => <CartesianSeries<_StationChartPoint, DateTime>>[
          StackedColumnSeries<_StationChartPoint, DateTime>(
            name: 'Charge (kWh)',
            groupName: 'energy',
            dataSource: data.points,
            xValueMapper: (p, _) => p.time,
            yValueMapper: (p, _) => p.chargeKwh,
            color: const Color(0xFFFC8452),
            width: 0.8,
          ),
          StackedColumnSeries<_StationChartPoint, DateTime>(
            name: 'Discharge (kWh)',
            groupName: 'energy',
            dataSource: data.points,
            xValueMapper: (p, _) => p.time,
            yValueMapper: (p, _) => p.dischargeKwh,
            color: const Color(0xFF597EF7),
            width: 0.8,
          ),
        ],
      _StationChartTab.power => <CartesianSeries<_StationChartPoint, DateTime>>[
          LineSeries<_StationChartPoint, DateTime>(
            name: 'PV (kW)',
            dataSource: data.points,
            xValueMapper: (p, _) => p.time,
            yValueMapper: (p, _) => p.pvKw,
            color: const Color(0xFFEE6666),
            width: 2,
          ),
          LineSeries<_StationChartPoint, DateTime>(
            name: 'ESS (kW)',
            dataSource: data.points,
            xValueMapper: (p, _) => p.time,
            yValueMapper: (p, _) => p.essKw,
            color: const Color(0xFF91CC75),
            width: 2,
          ),
          LineSeries<_StationChartPoint, DateTime>(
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
  const _ChartFullscreenPage({required this.chartData, required this.tab});
  final _StationChartData chartData;
  final _StationChartTab tab;

  @override
  State<_ChartFullscreenPage> createState() => _ChartFullscreenPageState();
}

class _ChartFullscreenPageState extends State<_ChartFullscreenPage> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  @override
  void dispose() {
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
      appBar: AppBar(title: const Text('Chart')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: _StationChartView(data: widget.chartData, tab: widget.tab),
        ),
      ),
    );
  }
}

_StationChartData _mockChartData({
  required _StationRange range,
  required DateTime anchor,
}) {
  final base = DateTime(anchor.year, anchor.month, anchor.day);
  int count;
  Duration step;
  switch (range) {
    case _StationRange.day:
      count = 96;
      step = const Duration(minutes: 15);
    case _StationRange.month:
      count = 120;
      step = const Duration(hours: 6);
    case _StationRange.year:
      count = 104;
      step = const Duration(days: 3);
    case _StationRange.total:
      count = 36;
      step = const Duration(days: 30);
  }

  final seed = base.millisecondsSinceEpoch ^ range.index;
  final rng = math.Random(seed);
  double noise(double scale) => (rng.nextDouble() * 2 - 1) * scale;
  double smooth(double prev, double target, double alpha) => prev * (1 - alpha) + target * alpha;

  final points = <_StationChartPoint>[];
  double sumCharge = 0.0;
  double sumDischarge = 0.0;
  double peakPv = 0.0;
  double peakEss = 0.0;
  double peakDiesel = 0.0;

  double chargeState = 40.0 + rng.nextDouble() * 30.0;
  double dischargeState = 35.0 + rng.nextDouble() * 25.0;
  double essState = 80.0 + rng.nextDouble() * 60.0;

  for (int i = 0; i < count; i++) {
    final t = base.add(step * i);
    final phase = (i / count) * 2 * math.pi;
    final dailyShape = (math.sin(phase - math.pi / 2) + 1) / 2;

    final chargeTarget = (30.0 + 90.0 * dailyShape) + noise(18.0);
    final dischargeTarget = (25.0 + 80.0 * (1 - dailyShape)) + noise(16.0);
    chargeState = smooth(chargeState, chargeTarget.clamp(0.0, 180.0), 0.25);
    dischargeState = smooth(dischargeState, dischargeTarget.clamp(0.0, 160.0), 0.22);

    final charge = chargeState;
    final dischargeAbs = dischargeState;
    final discharge = -dischargeAbs;

    final pv = (40.0 + 320.0 * dailyShape) + noise(35.0);
    final essTarget = 80.0 + 120.0 * (0.6 * dailyShape + 0.4) + noise(40.0);
    essState = smooth(essState, essTarget.clamp(0.0, 260.0), 0.18);
    final ess = essState;

    final dieselOn = rng.nextDouble() < (range == _StationRange.day ? 0.05 : 0.03);
    final diesel = dieselOn ? (60.0 + rng.nextDouble() * 160.0) : math.max(0.0, noise(6.0));

    final self = (50.0 + 45.0 * dailyShape + noise(10.0)).clamp(0.0, 100.0);

    points.add(
      _StationChartPoint(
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
    sumDischarge += dischargeAbs;
    if (pv > peakPv) peakPv = pv;
    if (ess > peakEss) peakEss = ess;
    if (diesel > peakDiesel) peakDiesel = diesel;
  }

  final revenue = (sumCharge - sumDischarge).abs() * 0.06;
  return _StationChartData(
    points: points,
    summaryCharge: sumCharge,
    summaryDischarge: sumDischarge,
    summaryRevenue: revenue,
    peakPvKw: peakPv,
    peakEssKw: peakEss,
    peakDieselKw: peakDiesel,
  );
}


