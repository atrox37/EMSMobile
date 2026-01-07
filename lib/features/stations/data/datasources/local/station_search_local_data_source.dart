// 电站搜索-本地数据源
//
// 用 Hive 持久化"搜索历史"。
// - 记录最近搜索（去重、最新在前、最多保留 20 条）
// - 支持清空
import 'package:hive_flutter/hive_flutter.dart';

class StationSearchLocalDataSource {
  static const String _boxName = 'station_search_box';
  static const String _historyKey = 'history';
  static const int _maxHistory = 20;

  Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(_boxName);
  }

  List<String> getHistory() {
    final box = Hive.box(_boxName);
    final raw = box.get(_historyKey);
    if (raw is List) {
      return raw.whereType<String>().toList(growable: false);
    }
    return const [];
  }

  Future<void> addQuery(String query) async {
    final q = query.trim();
    if (q.isEmpty) return;

    final box = Hive.box(_boxName);
    final list = getHistory().toList(growable: true);
    list.removeWhere((e) => e.toLowerCase() == q.toLowerCase());
    list.insert(0, q);
    if (list.length > _maxHistory) {
      list.removeRange(_maxHistory, list.length);
    }
    await box.put(_historyKey, list);
  }

  Future<void> clearHistory() async {
    final box = Hive.box(_boxName);
    await box.delete(_historyKey);
  }
}

