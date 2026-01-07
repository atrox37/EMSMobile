import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ems_mobile/l10n/app_localizations.dart';
import 'package:ems_mobile/core/widgets/common/states.dart';
import 'package:ems_mobile/features/stations/presentation/providers/station_providers.dart';
import 'package:ems_mobile/features/stations/models/station.dart';
import 'package:ems_mobile/app/router/app_router.dart';
import '../providers/alarm_providers.dart';
import '../widgets/alarm_card.dart';

// 告警列表页
//
// 展示所有告警的列表，包括：
// - 筛选栏：站点、等级、设备（三个按钮在同一行，点击后显示下拉菜单）
// - 告警列表：根据等级显示不同颜色
@RoutePage()
class AlarmListPage extends ConsumerStatefulWidget {
  const AlarmListPage({
    super.key,
    this.initialStationId,
    this.initialDeviceId,
  });

  final String? initialStationId;
  final String? initialDeviceId;

  @override
  ConsumerState<AlarmListPage> createState() => _AlarmListPageState();
}

class _AlarmListPageState extends ConsumerState<AlarmListPage> {
  String? _selectedStation;
  String? _selectedLevel;
  String? _selectedDevice;
  int? _openDropdownIndex; // 0: station, 1: level, 2: device
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // 只有在通过参数传递时才设置筛选条件，手动跳转时清除筛选条件
    if (widget.initialStationId != null) {
      _selectedStation = widget.initialStationId;
    }
    if (widget.initialDeviceId != null) {
      _selectedDevice = widget.initialDeviceId;
    }
  }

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
    final stationsList = stations.valueOrNull ?? <Station>[];
    
    final alarms = ref.watch(
      alarmListNotifierProvider(
        stationId: _selectedStation,
        level: _selectedLevel,
        deviceId: _selectedDevice,
        keyword: _searchQuery.isEmpty ? null : _searchQuery,
      ),
    );

    // 获取当前选中站点的设备列表（模拟数据，实际应从API获取）
    final devicesForStation = _getDevicesForStation(_selectedStation);

    return Scaffold(
      body: Column(
        children: [
          // 搜索框
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
            child: TextField(
              controller: _searchController,
              readOnly: true,
              showCursor: false,
              enableInteractiveSelection: false,
              onTap: () async {
                final result = await context.pushRoute<String>(
                  AlarmSearchRoute(initialQuery: _searchQuery),
                );
                if (result == null) return;
                setState(() {
                  _searchQuery = result;
                  _searchController.text = result;
                });
              },
              decoration: InputDecoration(
                hintText: 'Search alarm name',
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
          // 三个筛选按钮在同一行
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: _FilterButton(
                    label: _selectedStation == null 
                        ? l10n.station 
                        : stationsList.firstWhere((s) => s.id == _selectedStation, orElse: () => stationsList.first).name,
                    isOpen: _openDropdownIndex == 0,
                    isSelected: _selectedStation != null,
                    onTap: () {
                      setState(() {
                        _openDropdownIndex = _openDropdownIndex == 0 ? null : 0;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _FilterButton(
                    label: _selectedLevel == null 
                        ? l10n.level 
                        : switch (_selectedLevel) {
                            'critical' => 'Critical Alarm',
                            'severe' => 'Critical Alarm',
                            'warning' => 'Warning Alarm',
                            'info' => 'Info Alarm',
                            'normal' => 'Info Alarm',
                            _ => l10n.level,
                          },
                    isOpen: _openDropdownIndex == 1,
                    isSelected: _selectedLevel != null,
                    onTap: () {
                      setState(() {
                        _openDropdownIndex = _openDropdownIndex == 1 ? null : 1;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _FilterButton(
                    label: _selectedDevice == null 
                        ? l10n.device 
                        : (devicesForStation.firstWhere((d) => d['id'] == _selectedDevice, orElse: () => {'name': l10n.device})['name'] ?? l10n.device),
                    isOpen: _openDropdownIndex == 2,
                    isSelected: _selectedDevice != null,
                    onTap: () {
                      setState(() {
                        _openDropdownIndex = _openDropdownIndex == 2 ? null : 2;
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
          // 分割线
          Divider(height: 1, thickness: 1, color: theme.colorScheme.outlineVariant),
          
          // 下拉菜单（带遮罩）
          if (_openDropdownIndex != null)
            Expanded(
              child: Stack(
                children: [
                  // 遮罩层
                  Positioned.fill(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _openDropdownIndex = null;
                        });
                      },
                      child: Container(
                        color: Colors.black.withValues(alpha: 0.3),
                      ),
                    ),
                  ),
                  // 下拉菜单
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      constraints: const BoxConstraints(maxHeight: 300),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ListView(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        children: _buildDropdownItems(_openDropdownIndex!, stationsList, devicesForStation, l10n),
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            // 告警列表
            Expanded(
              child: alarms.when(
                loading: () => const LoadingView(),
                error: (e, _) => ErrorView(
                  message: e.toString(),
                  onRetry: () {
                    ref.read(
                      alarmListNotifierProvider(
                        stationId: _selectedStation,
                        level: _selectedLevel,
                        deviceId: _selectedDevice,
                        keyword: _searchQuery.isEmpty ? null : _searchQuery,
                      ).notifier,
                    ).refresh(
                      stationId: _selectedStation,
                      level: _selectedLevel,
                      deviceId: _selectedDevice,
                      keyword: _searchQuery.isEmpty ? null : _searchQuery,
                    );
                  },
                ),
                data: (list) {
                  if (list.isEmpty) {
                    return EmptyView(message: l10n.empty);
                  }
                  return RefreshIndicator(
                    onRefresh: () async {
                      await ref.read(
                        alarmListNotifierProvider(
                          stationId: _selectedStation,
                          level: _selectedLevel,
                          deviceId: _selectedDevice,
                          keyword: _searchQuery.isEmpty ? null : _searchQuery,
                        ).notifier,
                      ).refresh(
                        stationId: _selectedStation,
                        level: _selectedLevel,
                        deviceId: _selectedDevice,
                        keyword: _searchQuery.isEmpty ? null : _searchQuery,
                      );
                    },
                    child: ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: list.length,
                      separatorBuilder: (context, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final alarm = list[index];
                        return AlarmCard(alarm: alarm);
                      },
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _buildDropdownItems(int index, List<Station> stations, List<Map<String, String>> devices, AppLocalizations l10n) {
    switch (index) {
      case 0: // Station
        return [
          _DropdownItem(
            label: 'All Stations',
            isSelected: _selectedStation == null,
            onTap: () {
              setState(() {
                _selectedStation = null;
                _selectedDevice = null; // 清空设备选择
                _openDropdownIndex = null;
              });
            },
          ),
          ...stations.map((station) => _DropdownItem(
                label: station.name,
                isSelected: _selectedStation == station.id,
                onTap: () {
                  setState(() {
                    _selectedStation = station.id;
                    _selectedDevice = null; // 清空设备选择
                    _openDropdownIndex = null;
                  });
                },
              )),
        ];
      case 1: // Level
        return [
          _DropdownItem(
            label: 'All Levels',
            isSelected: _selectedLevel == null,
            onTap: () {
              setState(() {
                _selectedLevel = null;
                _openDropdownIndex = null;
              });
            },
          ),
          _DropdownItem(
            label: 'Critical Alarm',
            isSelected: _selectedLevel == 'critical' || _selectedLevel == 'severe',
            onTap: () {
              setState(() {
                _selectedLevel = 'critical';
                _openDropdownIndex = null;
              });
            },
          ),
          _DropdownItem(
            label: 'Warning Alarm',
            isSelected: _selectedLevel == 'warning',
            onTap: () {
              setState(() {
                _selectedLevel = 'warning';
                _openDropdownIndex = null;
              });
            },
          ),
          _DropdownItem(
            label: 'Info Alarm',
            isSelected: _selectedLevel == 'info' || _selectedLevel == 'normal',
            onTap: () {
              setState(() {
                _selectedLevel = 'info';
                _openDropdownIndex = null;
              });
            },
          ),
        ];
      case 2: // Device
        return [
          _DropdownItem(
            label: 'All Devices',
            isSelected: _selectedDevice == null,
            onTap: () {
              setState(() {
                _selectedDevice = null;
                _openDropdownIndex = null;
              });
            },
          ),
          ...devices.map((device) => _DropdownItem(
                label: device['name']!,
                isSelected: _selectedDevice == device['id'],
                onTap: () {
                  setState(() {
                    _selectedDevice = device['id'];
                    _openDropdownIndex = null;
                  });
                },
              )),
        ];
      default:
        return [];
    }
  }

  // 获取站点的设备列表（模拟数据）
  List<Map<String, String>> _getDevicesForStation(String? stationId) {
    if (stationId == null) return [];
    // 模拟设备数据
    return [
      {'id': 'device-001', 'name': 'PV-Inverter-A1'},
      {'id': 'device-002', 'name': 'PV-Inverter-A2'},
      {'id': 'device-003', 'name': 'ESS-Battery-Pack-1'},
      {'id': 'device-004', 'name': 'ESS-Battery-Pack-2'},
    ];
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({
    required this.label,
    required this.isOpen,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isOpen;
  final bool isSelected; // 是否选择了非全部选项
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const height = 28.0; // 固定高度
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(height / 2), // border-radius = 高度的一半
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(height / 2), // border-radius = 高度的一半
          border: Border.all(
            color: isOpen ? theme.colorScheme.secondary : theme.colorScheme.outlineVariant,
            width: isOpen ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isSelected ? theme.colorScheme.secondary : theme.colorScheme.onSurface,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              isOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
              size: 16,
              color: isSelected ? theme.colorScheme.secondary : theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _DropdownItem extends StatelessWidget {
  const _DropdownItem({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected 
              ? theme.colorScheme.secondaryContainer.withValues(alpha: 0.3)
              : null,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.bodyMedium,
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check,
                color: theme.colorScheme.secondary,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}

