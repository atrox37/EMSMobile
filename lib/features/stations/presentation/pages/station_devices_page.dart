import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:auto_route/auto_route.dart';
import 'package:ems_mobile/app/router/app_router.dart';

// 电站设备页
//
// 展示电站下的所有设备列表
class StationDevicesPage extends StatefulWidget {
  const StationDevicesPage({super.key, required this.stationId});

  final String stationId;

  @override
  State<StationDevicesPage> createState() => _StationDevicesPageState();
}

class _StationDevicesPageState extends State<StationDevicesPage> {
  _DeviceFilter _filter = _DeviceFilter.pv;
  final Set<String> _expanded = <String>{};

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 模拟设备数据（后续接真实接口时替换这里即可）
    final pvNames = [
      'PV-Inverter-A1', 'PV-Inverter-A2', 'PV-Inverter-B1', 'PV-Inverter-B2',
      'PV-Inverter-C1', 'PV-Inverter-C2', 'PV-Inverter-D1', 'PV-Inverter-D2',
      'PV-Inverter-E1', 'PV-Inverter-E2', 'PV-Inverter-F1', 'PV-Inverter-F2',
    ];
    final pvList = List.generate(
      12,
      (i) => _PvDevice(
        name: pvNames[i],
        index: i + 1,
        capacityKw: 25.0 + (i % 3) * 5,
        pKw: 30.0 + (i % 4) * 3,
        qKvar: 0.1 + (i % 2) * 0.05,
        iA: 18 + (i % 3),
        uV: 220 + (i % 2) * 2,
        energyKwh: 15.0 + (i % 5) * 2,
        running: '${4 + (i % 3)}h${30 + (i % 30)}min',
        online: i != 3 && i != 7,
        alarmCount: i == 3 ? 2 : (i == 7 ? 1 : 0),
      ),
    );
    
    final essNames = [
      'ESS-Battery-Pack-1', 'ESS-Battery-Pack-2', 'ESS-Battery-Pack-3',
    ];
    final essList = List.generate(
      3,
      (i) => _EssDevice(
        name: essNames[i],
        index: i + 1,
        capacity: '${250 + i * 50} kWh/${80 + i * 10}kW',
        pKw: 35.0 + (i % 2) * 5,
        qKvar: 0.1 + i * 0.05,
        uV: 220.0 + i,
        iA: 18.0 + i,
        chargeKwh: 20.0 + i * 5.0,
        dischargeKwh: 35.0 + i * 3.0,
        online: i != 1,
        alarmCount: i == 1 ? 1 : 0,
      ),
    );
    
    final dieselNames = [
      'Diesel-Generator-Main', 'Diesel-Generator-Backup',
    ];
    final dieselList = List.generate(
      2,
      (i) => _DieselDevice(
        name: dieselNames[i],
        index: i + 1,
        capacityKw: 400.0 + i * 50,
        pKw: 40.0 + i * 5,
        energyKwh: 20.0 + i * 3,
        oil: '${85 - i * 5}%/ ${30 + i * 5}L',
        uV: 220.0 + i,
        iA: 20.0 + i,
        online: true,
        alarmCount: i == 1 ? 1 : 0,
      ),
    );
    
    final sensorNames = [
      'Temp-Sensor-Cabinet-A', 'Temp-Sensor-Cabinet-B', 'Temp-Sensor-Cabinet-C',
      'Temp-Sensor-Outdoor-1', 'Temp-Sensor-Outdoor-2', 'Temp-Sensor-Inverter-1',
      'Temp-Sensor-Inverter-2', 'Temp-Sensor-Battery-1', 'Temp-Sensor-Battery-2',
      'Temp-Sensor-Control',
    ];
    final sensorList = List.generate(
      10,
      (i) => _SensorDevice(
        name: sensorNames[i],
        index: i + 1,
        temp1: 22 + (i % 5),
        location: i < 3 ? 'Electrical Cabinet ${String.fromCharCode(65 + i)}' : 
                 i < 6 ? 'Outdoor Area ${i - 2}' :
                 i < 8 ? 'Inverter Room ${i - 5}' :
                 i < 10 ? 'Battery Room ${i - 7}' : 'Control Room',
        online: i != 6,
        alarmCount: i == 6 ? 3 : 0,
      ),
    );

    final allDevices = <_DeviceCardModel>[
      ...pvList.map(_DeviceCardModel.fromPv),
      ...essList.map(_DeviceCardModel.fromEss),
      ...dieselList.map(_DeviceCardModel.fromDiesel),
      ...sensorList.map(_DeviceCardModel.fromSensor),
    ];
    final visible = allDevices.where((d) => d.type == _filter).toList(growable: false);

    return Column(
      children: [
        // ✅ 分类 row：字体更小 + 背景更突出（圆角=高度一半的按钮）
        Container(
          margin: const EdgeInsets.fromLTRB(12, 10, 12, 0),
          padding: EdgeInsets.zero,
          // decoration: BoxDecoration(
          //   // color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
          //   // borderRadius: BorderRadius.circular(16),
          //   border: Border.bottom(color: theme.colorScheme.outlineVariant),
          // ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
            children: [
                _PillTab(
                  text: 'PV(${pvList.length})',
                  selected: _filter == _DeviceFilter.pv,
                  onTap: () => setState(() => _filter = _DeviceFilter.pv),
                  fontSize: 12,
                ),
                const SizedBox(width: 10),
                _PillTab(
                  text: 'ESS(${essList.length})',
                  selected: _filter == _DeviceFilter.ess,
                  onTap: () => setState(() => _filter = _DeviceFilter.ess),
                  fontSize: 12,
                ),
                const SizedBox(width: 10),
                _PillTab(
                  text: 'Diesel(${dieselList.length})',
                  selected: _filter == _DeviceFilter.diesel,
                  onTap: () => setState(() => _filter = _DeviceFilter.diesel),
                  fontSize: 12,
                ),
                const SizedBox(width: 10),
                _PillTab(
                  text: 'Sensor(${sensorList.length})',
                  selected: _filter == _DeviceFilter.sensor,
                  onTap: () => setState(() => _filter = _DeviceFilter.sensor),
                  fontSize: 12,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),

        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
            itemCount: visible.length,
            separatorBuilder: (context, index) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              final d = visible[index];
              final expanded = _expanded.contains(d.key);
              return _DeviceExpandableCard(
                model: d,
                expanded: expanded,
                stationId: widget.stationId,
                onToggle: () {
                  setState(() {
                    if (expanded) {
                      _expanded.remove(d.key);
                    } else {
                      _expanded.add(d.key);
                    }
                  });
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

// -------- UI building blocks --------

enum _DeviceFilter { pv, ess, diesel, sensor }

class _PillTab extends StatelessWidget {
  const _PillTab({
    required this.text,
    required this.selected,
    required this.onTap,
    this.fontSize = 13,
  });
  final String text;
  final bool selected;
  final VoidCallback onTap;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const h = 32.0;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(h / 2),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: h,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? theme.colorScheme.secondary.withValues(alpha: 0.16) : Colors.transparent,
          borderRadius: BorderRadius.circular(h / 2),
          border: Border.all(
            color: selected ? theme.colorScheme.secondary : theme.colorScheme.outlineVariant,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? theme.colorScheme.secondary : theme.colorScheme.onSurfaceVariant,
            fontSize: fontSize,
          ),
        ),
      ),
    );
  }
}

class _MetricItem {
  const _MetricItem({required this.label, required this.value});
  final String label;
  final String value;
}

class _MetricsGrid extends StatelessWidget {
  const _MetricsGrid({required this.items});
  final List<_MetricItem> items;

  bool _isLongText(_MetricItem item) {
    // Location等长文本需要占据一行
    return item.label == 'Location' || item.value.length > 15;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    // 分离需要占据一行的项目和普通项目
    final longTextItems = <_MetricItem>[];
    final normalItems = <_MetricItem>[];
    
    for (final item in items) {
      if (_isLongText(item)) {
        longTextItems.add(item);
      } else {
        normalItems.add(item);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 普通项目：2列网格
        if (normalItems.isNotEmpty)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: normalItems.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 3.8,
            ),
            itemBuilder: (context, i) {
              final it = normalItems[i];
              return Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      it.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Flexible(
                      child: Text(
                        it.value,
                        style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        // 长文本项目：占据一行
        ...longTextItems.map((it) => Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Container(
                width: double.infinity,
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      '${it.label}: ',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        it.value,
                        style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ],
                ),
              ),
            )),
      ],
    );
  }
}

// -------- Data models (mock) --------

abstract class _Online {
  bool get online;
  int get alarmCount;
}

class _PvDevice implements _Online {
  _PvDevice({
    required this.name,
    required this.index,
    required this.capacityKw,
    required this.pKw,
    required this.qKvar,
    required this.iA,
    required this.uV,
    required this.energyKwh,
    required this.running,
    required this.online,
    required this.alarmCount,
  });

  final String name;
  final int index;
  final double capacityKw;
  final double pKw;
  final double qKvar;
  final double iA;
  final double uV;
  final double energyKwh;
  final String running;
  @override
  final bool online;
  @override
  final int alarmCount;
}

class _EssDevice implements _Online {
  _EssDevice({
    required this.name,
    required this.index,
    required this.capacity,
    required this.pKw,
    required this.qKvar,
    required this.uV,
    required this.iA,
    required this.chargeKwh,
    required this.dischargeKwh,
    required this.online,
    required this.alarmCount,
  });
  final String name;
  final int index;
  final String capacity;
  final double pKw;
  final double qKvar;
  final double uV;
  final double iA;
  final double chargeKwh;
  final double dischargeKwh;
  @override
  final bool online;
  @override
  final int alarmCount;
}

class _DieselDevice implements _Online {
  _DieselDevice({
    required this.name,
    required this.index,
    required this.capacityKw,
    required this.pKw,
    required this.energyKwh,
    required this.oil,
    required this.uV,
    required this.iA,
    required this.online,
    required this.alarmCount,
  });
  final String name;
  final int index;
  final double capacityKw;
  final double pKw;
  final double energyKwh;
  final String oil;
  final double uV;
  final double iA;
  @override
  final bool online;
  @override
  final int alarmCount;
}

class _SensorDevice implements _Online {
  _SensorDevice({
    required this.name,
    required this.index,
    required this.temp1,
    required this.location,
    required this.online,
    required this.alarmCount,
  });
  final String name;
  final int index;
  final int temp1;
  final String location;
  @override
  final bool online;
  @override
  final int alarmCount;
}

// -------- New device card (expandable) --------

enum _DeviceStatus { online, offline, alarm }

class _DeviceCardModel {
  const _DeviceCardModel({
    required this.key,
    required this.name,
    required this.type,
    required this.status,
    required this.alarmCount,
    required this.capacity,
    required this.metrics,
  });

  final String key;
  final String name; // "1#" etc.
  final _DeviceFilter type;
  final _DeviceStatus status;
  final int alarmCount;
  final String? capacity;
  final List<_MetricItem> metrics;

  static _DeviceCardModel fromPv(_PvDevice d) => _DeviceCardModel(
        key: 'pv-${d.name}',
        name: d.name,
        type: _DeviceFilter.pv,
        status: d.alarmCount > 0 ? _DeviceStatus.alarm : (d.online ? _DeviceStatus.online : _DeviceStatus.offline),
        alarmCount: d.alarmCount,
        capacity: '${d.capacityKw.toStringAsFixed(0)} kW',
        metrics: [
          _MetricItem(label: 'P', value: '${d.pKw.toStringAsFixed(0)} kW'),
          _MetricItem(label: 'Q', value: '${d.qKvar.toStringAsFixed(1)} kVar'),
          _MetricItem(label: 'I', value: '${d.iA.toStringAsFixed(0)} A'),
          _MetricItem(label: 'U', value: '${d.uV.toStringAsFixed(0)} V'),
          _MetricItem(label: 'Energy', value: '${d.energyKwh.toStringAsFixed(0)} kWh'),
          _MetricItem(label: 'Running', value: d.running),
        ],
      );

  static _DeviceCardModel fromEss(_EssDevice d) => _DeviceCardModel(
        key: 'ess-${d.name}',
        name: d.name,
        type: _DeviceFilter.ess,
        status: d.alarmCount > 0 ? _DeviceStatus.alarm : (d.online ? _DeviceStatus.online : _DeviceStatus.offline),
        alarmCount: d.alarmCount,
        capacity: d.capacity,
        metrics: [
          _MetricItem(label: 'P', value: '${d.pKw.toStringAsFixed(0)} kW'),
          _MetricItem(label: 'Q', value: '${d.qKvar.toStringAsFixed(1)} kVar'),
          _MetricItem(label: 'U', value: '${d.uV.toStringAsFixed(0)} V'),
          _MetricItem(label: 'I', value: '${d.iA.toStringAsFixed(0)} A'),
          _MetricItem(label: 'Charge', value: '${d.chargeKwh.toStringAsFixed(0)} kWh'),
          _MetricItem(label: 'Discharge', value: '${d.dischargeKwh.toStringAsFixed(0)} kWh'),
        ],
      );

  static _DeviceCardModel fromDiesel(_DieselDevice d) => _DeviceCardModel(
        key: 'diesel-${d.name}',
        name: d.name,
        type: _DeviceFilter.diesel,
        status: d.alarmCount > 0 ? _DeviceStatus.alarm : (d.online ? _DeviceStatus.online : _DeviceStatus.offline),
        alarmCount: d.alarmCount,
        capacity: '${d.capacityKw.toStringAsFixed(0)} kW',
        metrics: [
          _MetricItem(label: 'P', value: '${d.pKw.toStringAsFixed(0)} kW'),
          _MetricItem(label: 'U', value: '${d.uV.toStringAsFixed(0)} V'),
          _MetricItem(label: 'I', value: '${d.iA.toStringAsFixed(0)} A'),
          _MetricItem(label: 'Energy', value: '${d.energyKwh.toStringAsFixed(0)} kWh'),
          _MetricItem(label: 'Oil', value: d.oil),
        ],
      );

  static _DeviceCardModel fromSensor(_SensorDevice d) => _DeviceCardModel(
        key: 'sensor-${d.name}',
        name: d.name,
        type: _DeviceFilter.sensor,
        status: d.alarmCount > 0 ? _DeviceStatus.alarm : (d.online ? _DeviceStatus.online : _DeviceStatus.offline),
        alarmCount: d.alarmCount,
        capacity: null,
        metrics: [
          _MetricItem(label: 'Temp1', value: '${d.temp1}'),
          _MetricItem(label: 'Location', value: d.location),
        ],
      );
}

class _DeviceExpandableCard extends StatelessWidget {
  const _DeviceExpandableCard({
    required this.model,
    required this.expanded,
    required this.stationId,
    required this.onToggle,
  });

  final _DeviceCardModel model;
  final bool expanded;
  final String stationId;
  final VoidCallback onToggle;

  Color get _statusColor => switch (model.status) {
        _DeviceStatus.online => Colors.green,
        _DeviceStatus.offline => Colors.grey,
        _DeviceStatus.alarm => const Color(0xFFFF6900),
      };

  IconData get _statusIcon => switch (model.status) {
        _DeviceStatus.online => Icons.check_circle,
        _DeviceStatus.offline => Icons.cloud_off,
        _DeviceStatus.alarm => Icons.warning_amber_rounded,
      };

  String get _statusText => switch (model.status) {
        _DeviceStatus.online => 'Online',
        _DeviceStatus.offline => 'Offline',
        _DeviceStatus.alarm => 'Alarm',
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Stack(
      children: [
        Card(
                child: Padding(
            padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 设备名称和状态（状态在右侧）
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              model.name,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          // 状态模块（缩小，可点击跳转）
                          InkWell(
                            onTap: () {
                              if (model.status == _DeviceStatus.alarm) {
                                // 告警状态：跳转到告警页面，并自动筛选站点和设备
                                context.pushRoute(
                                  AlarmListRoute(
                                    initialStationId: stationId,
                                    initialDeviceId: model.key,
                                  ),
                                );
                              }
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: Badge(
                              label: model.status == _DeviceStatus.alarm && model.alarmCount > 0
                                  ? Text(
                                      '${model.alarmCount}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 9,
                                      ),
                                    )
                                  : null,
                              backgroundColor: model.status == _DeviceStatus.alarm && model.alarmCount > 0
                                  ? _statusColor
                                  : Colors.transparent,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                decoration: BoxDecoration(
                                  color: _statusColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: _statusColor),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(_statusIcon, size: 12, color: _statusColor),
                                    const SizedBox(width: 4),
                                    Text(
                                      _statusText,
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: _statusColor,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                const SizedBox(height: 10),
                if (model.capacity != null)
                  Container(
                    width: double.infinity,
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: theme.colorScheme.primary.withValues(alpha: 0.3),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.battery_charging_full,
                          size: 16,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Capacity: ${model.capacity}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w800,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                        const SizedBox(height: 12),
                _MetricsGrid(items: model.metrics),
                const SizedBox(height: 10),
                // 分割线
                Divider(height: 1, thickness: 1, color: theme.colorScheme.outlineVariant),
                const SizedBox(height: 2),
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    onPressed: onToggle,
                    icon: Icon(expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down),
                    padding: const EdgeInsets.all(4),
                    constraints: const BoxConstraints(),
                  ),
                ),
                if (expanded) ...[
                  const SizedBox(height: 6),
                  _DeviceMiniCharts(type: model.type),
                      ],
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

class _DeviceMiniCharts extends StatefulWidget {
  const _DeviceMiniCharts({required this.type});
  final _DeviceFilter type;

  @override
  State<_DeviceMiniCharts> createState() => _DeviceMiniChartsState();
}

enum _DeviceMiniChartTab { energy, power }
enum _DeviceMiniRange { day, month, year, total }

class _DeviceMiniChartsState extends State<_DeviceMiniCharts> {
  final PageController _chartPageController = PageController();
  _DeviceMiniChartTab _tab = _DeviceMiniChartTab.energy;
  _DeviceMiniRange _range = _DeviceMiniRange.day;
  DateTime _anchor = DateTime.now();

  bool get _hasEnergy => widget.type != _DeviceFilter.sensor;

  @override
  void initState() {
    super.initState();
    // 设置初始页面：如果有energy则选择energy，否则选择power
    if (!_hasEnergy) {
      _tab = _DeviceMiniChartTab.power;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _chartPageController.jumpToPage(_hasEnergy ? 0 : 0);
    });
  }

  @override
  void dispose() {
    _chartPageController.dispose();
    super.dispose();
  }

  void _shiftAnchor(int direction) {
    if (_range == _DeviceMiniRange.total) return;
    setState(() {
      _anchor = switch (_range) {
        _DeviceMiniRange.day => DateTime(_anchor.year, _anchor.month, _anchor.day + direction),
        _DeviceMiniRange.month => DateTime(_anchor.year, _anchor.month + direction, 1),
        _DeviceMiniRange.year => DateTime(_anchor.year + direction, 1, 1),
        _DeviceMiniRange.total => _anchor,
      };
    });
  }

  String _rangeLabel(_DeviceMiniRange r) => switch (r) {
        _DeviceMiniRange.day => 'Day',
        _DeviceMiniRange.month => 'Month',
        _DeviceMiniRange.year => 'Year',
        _DeviceMiniRange.total => 'Total',
      };

  String _tabLabel(_DeviceMiniChartTab t) => switch (t) {
        _DeviceMiniChartTab.energy => 'Energy Statistics',
        _DeviceMiniChartTab.power => 'Power Curve',
      };

  String _anchorText() {
    final d = _anchor;
    return switch (_range) {
      _DeviceMiniRange.day => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}',
      _DeviceMiniRange.month => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}',
      _DeviceMiniRange.year => d.year.toString().padLeft(4, '0'),
      _DeviceMiniRange.total => '',
    };
  }

  _DeviceChartData _mockChartData() {
    // 生成模拟数据
    final now = DateTime.now();
    final base = DateTime(now.year, now.month, now.day);
    int count;
    Duration step;
    switch (_range) {
      case _DeviceMiniRange.day:
        count = 24;
        step = const Duration(hours: 1);
      case _DeviceMiniRange.month:
        count = 30;
        step = const Duration(days: 1);
      case _DeviceMiniRange.year:
        count = 12;
        step = const Duration(days: 30);
      case _DeviceMiniRange.total:
        count = 12;
        step = const Duration(days: 30);
    }

    final points = List.generate(
      count,
      (i) => _DeviceChartPoint(
        base.add(step * i),
        charge: (i * 5 % 17 + 6).toDouble(),
        discharge: (i * 4 % 13 + 3).toDouble(),
        power: switch (widget.type) {
          _DeviceFilter.pv => (i * 9 % 30 + 12).toDouble(),
          _DeviceFilter.ess => (i * 7 % 26 + 10).toDouble(),
          _DeviceFilter.diesel => (i * 5 % 18 + 6).toDouble(),
          _DeviceFilter.sensor => (i * 3 % 12 + 2).toDouble(),
        },
      ),
    );

    return _DeviceChartData(
      points: points,
      summaryCharge: points.map((p) => p.charge).reduce((a, b) => a + b),
      summaryDischarge: points.map((p) => p.discharge).reduce((a, b) => a + b),
      peakPower: points.map((p) => p.power).reduce((a, b) => a > b ? a : b),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final chartData = _mockChartData();

    List<Widget> legendForTab() {
      if (!_hasEnergy && _tab == _DeviceMiniChartTab.energy) return [];
      return switch (_tab) {
        _DeviceMiniChartTab.energy => [
            const _DeviceLegendDot(color: Color(0xFFFC8452), text: 'Charge (kWh)'),
            if (widget.type == _DeviceFilter.ess)
              const _DeviceLegendDot(color: Color(0xFF597EF7), text: 'Discharge (kWh)'),
          ],
        _DeviceMiniChartTab.power => [
            _DeviceLegendDot(
              color: switch (widget.type) {
                _DeviceFilter.pv => const Color(0xFFEE6666),
                _DeviceFilter.ess => const Color(0xFF91CC75),
                _DeviceFilter.diesel => const Color(0xFFFFE58F),
                _DeviceFilter.sensor => theme.colorScheme.primary,
              },
              text: switch (widget.type) {
                _DeviceFilter.pv => 'PV (kW)',
                _DeviceFilter.ess => 'ESS (kW)',
                _DeviceFilter.diesel => 'Diesel (kW)',
                _DeviceFilter.sensor => 'Sensor (kW)',
              },
            ),
          ],
      };
    }

    Widget tabText(_DeviceMiniChartTab t) {
      final selected = _tab == t;
      return InkWell(
        onTap: () {
          setState(() => _tab = t);
          if (_hasEnergy) {
            _chartPageController.animateToPage(
              t.index,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
            );
          } else {
            // 没有energy时，只有power页面，索引为0
            _chartPageController.animateToPage(
              0,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Text(
            _tabLabel(t),
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: selected ? 18 : 16,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w400,
              color: selected ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    Widget rangeSegment(_DeviceMiniRange r) {
      final selected = _range == r;
      return Expanded(
        child: InkWell(
          onTap: () => setState(() => _range = r),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            margin: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: selected ? theme.colorScheme.secondary.withValues(alpha: 0.16) : Colors.transparent,
              borderRadius: BorderRadius.circular(18),
            ),
            alignment: Alignment.center,
            child: Text(
              _rangeLabel(r),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: selected ? theme.colorScheme.secondary : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Tab 切换
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              if (_hasEnergy) tabText(_DeviceMiniChartTab.energy),
              if (_hasEnergy) const SizedBox(width: 14),
              tabText(_DeviceMiniChartTab.power),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 时间范围选择器
        Container(
          height: 40,
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: Row(
            children: [
              rangeSegment(_DeviceMiniRange.day),
              rangeSegment(_DeviceMiniRange.month),
              rangeSegment(_DeviceMiniRange.year),
              rangeSegment(_DeviceMiniRange.total),
            ],
          ),
        ),

        // 日期选择器
        if (_range != _DeviceMiniRange.total) ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: () => _shiftAnchor(-1),
                icon: const Icon(Icons.chevron_left),
                visualDensity: VisualDensity.compact,
              ),
              Text(
                _anchorText(),
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              IconButton(
                onPressed: () => _shiftAnchor(1),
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
                    switch (_range) {
                      _DeviceMiniRange.day => 'Today',
                      _DeviceMiniRange.month => 'This Month',
                      _DeviceMiniRange.year => 'This Year',
                      _DeviceMiniRange.total => 'Total',
                    },
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ...switch (_tab) {
                    _DeviceMiniChartTab.energy => [
                        Text('Charge: ${chartData.summaryCharge.toStringAsFixed(0)} kWh', style: theme.textTheme.bodyMedium),
                        if (widget.type == _DeviceFilter.ess) ...[
                          const SizedBox(height: 2),
                          Text('Discharge: ${chartData.summaryDischarge.toStringAsFixed(0)} kWh', style: theme.textTheme.bodyMedium),
                        ],
                      ],
                    _DeviceMiniChartTab.power => [
                        Text('Peak: ${chartData.peakPower.toStringAsFixed(0)} kW', style: theme.textTheme.bodyMedium),
                      ],
                  },
                  const SizedBox(height: 10),
                  Wrap(spacing: 10, runSpacing: 6, children: legendForTab()),
                ],
              ),
            ),
            // 全屏按钮
            Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: const Icon(Icons.fullscreen),
                onPressed: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => _DeviceChartFullscreenPage(
                        chartData: chartData,
                        tab: _tab,
                        type: widget.type,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),
        SizedBox(
          height: 180,
          child: PageView(
            controller: _chartPageController,
            onPageChanged: (idx) {
              if (_hasEnergy) {
                setState(() => _tab = _DeviceMiniChartTab.values[idx]);
              } else {
                setState(() => _tab = _DeviceMiniChartTab.power);
              }
            },
            children: _hasEnergy
                ? [
                    _DeviceChartView(data: chartData, tab: _DeviceMiniChartTab.energy, type: widget.type),
                    _DeviceChartView(data: chartData, tab: _DeviceMiniChartTab.power, type: widget.type),
                  ]
                : [
                    _DeviceChartView(data: chartData, tab: _DeviceMiniChartTab.power, type: widget.type),
                  ],
          ),
        ),
      ],
    );
  }
}

class _DeviceLegendDot extends StatelessWidget {
  const _DeviceLegendDot({required this.color, required this.text});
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

class _DeviceChartPoint {
  const _DeviceChartPoint(this.time, {required this.charge, required this.discharge, required this.power});
  final DateTime time;
  final double charge;
  final double discharge;
  final double power;
}

class _DeviceChartData {
  const _DeviceChartData({
    required this.points,
    required this.summaryCharge,
    required this.summaryDischarge,
    required this.peakPower,
  });
  final List<_DeviceChartPoint> points;
  final double summaryCharge;
  final double summaryDischarge;
  final double peakPower;
}

class _DeviceChartView extends StatelessWidget {
  const _DeviceChartView({required this.data, required this.tab, required this.type});
  final _DeviceChartData data;
  final _DeviceMiniChartTab tab;
  final _DeviceFilter type;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final trackball = TrackballBehavior(
      enable: true,
      activationMode: ActivationMode.singleTap,
      tooltipDisplayMode: TrackballDisplayMode.groupAllPoints,
      markerSettings: const TrackballMarkerSettings(
        markerVisibility: TrackballVisibilityMode.visible,
      ),
    );

    final yAxis = switch (tab) {
      _DeviceMiniChartTab.energy => NumericAxis(
          majorGridLines: MajorGridLines(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6)),
          labelStyle: theme.textTheme.bodySmall,
          title: AxisTitle(text: 'kWh', textStyle: theme.textTheme.bodySmall),
        ),
      _DeviceMiniChartTab.power => NumericAxis(
          majorGridLines: MajorGridLines(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6)),
          labelStyle: theme.textTheme.bodySmall,
          title: AxisTitle(text: 'kW', textStyle: theme.textTheme.bodySmall),
        ),
    };

    final series = switch (tab) {
      _DeviceMiniChartTab.energy => <CartesianSeries<_DeviceChartPoint, DateTime>>[
          StackedColumnSeries<_DeviceChartPoint, DateTime>(
            name: 'Charge (kWh)',
            groupName: 'energy',
            dataSource: data.points,
            xValueMapper: (p, _) => p.time,
            yValueMapper: (p, _) => p.charge,
            color: const Color(0xFFFC8452),
            width: 0.8,
          ),
          if (type == _DeviceFilter.ess)
            StackedColumnSeries<_DeviceChartPoint, DateTime>(
              name: 'Discharge (kWh)',
              groupName: 'energy',
              dataSource: data.points,
              xValueMapper: (p, _) => p.time,
              yValueMapper: (p, _) => p.discharge,
              color: const Color(0xFF597EF7),
              width: 0.8,
            ),
        ],
      _DeviceMiniChartTab.power => <CartesianSeries<_DeviceChartPoint, DateTime>>[
          LineSeries<_DeviceChartPoint, DateTime>(
            name: switch (type) {
              _DeviceFilter.pv => 'PV (kW)',
              _DeviceFilter.ess => 'ESS (kW)',
              _DeviceFilter.diesel => 'Diesel (kW)',
              _DeviceFilter.sensor => 'Sensor (kW)',
            },
            dataSource: data.points,
            xValueMapper: (p, _) => p.time,
            yValueMapper: (p, _) => p.power,
            color: switch (type) {
              _DeviceFilter.pv => const Color(0xFFEE6666),
              _DeviceFilter.ess => const Color(0xFF91CC75),
              _DeviceFilter.diesel => const Color(0xFFFFE58F),
              _DeviceFilter.sensor => theme.colorScheme.primary,
            },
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

class _DeviceChartFullscreenPage extends StatefulWidget {
  const _DeviceChartFullscreenPage({
    required this.chartData,
    required this.tab,
    required this.type,
  });
  final _DeviceChartData chartData;
  final _DeviceMiniChartTab tab;
  final _DeviceFilter type;

  @override
  State<_DeviceChartFullscreenPage> createState() => _DeviceChartFullscreenPageState();
}

class _DeviceChartFullscreenPageState extends State<_DeviceChartFullscreenPage> {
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
          child: _DeviceChartView(
            data: widget.chartData,
            tab: widget.tab,
            type: widget.type,
          ),
        ),
      ),
    );
  }
}

