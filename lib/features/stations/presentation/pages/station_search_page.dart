import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:ems_mobile/features/stations/data/datasources/local/station_search_local_data_source.dart';

// 电站搜索页
//
// - 展示搜索历史（胶囊样式：borderRadius = 高度/2）
// - 支持一键清空历史
// - 选中/提交后返回搜索关键字给上一页
@RoutePage()
class StationSearchPage extends StatefulWidget {
  const StationSearchPage({super.key, this.initialQuery});

  final String? initialQuery;

  @override
  State<StationSearchPage> createState() => _StationSearchPageState();
}

class _StationSearchPageState extends State<StationSearchPage> {
  final _ds = StationSearchLocalDataSource();
  late final TextEditingController _controller;

  List<String> _history = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery ?? '');
    _load();
  }

  Future<void> _load() async {
    await _ds.init();
    if (!mounted) return;
    setState(() {
      _history = _ds.getHistory();
      _loading = false;
    });
  }

  Future<void> _submit(String value) async {
    final q = value.trim();
    if (q.isEmpty) return;
    await _ds.addQuery(q);
    if (!mounted) return;
    Navigator.of(context).pop(q);
  }

  Future<void> _clear() async {
    await _ds.clearHistory();
    if (!mounted) return;
    setState(() => _history = const []);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Station'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _controller,
              autofocus: true,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Enter station name',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
              ),
              onSubmitted: _submit,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  'Search History',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                TextButton(
                  onPressed: _history.isEmpty ? null : _clear,
                  child: const Text('Clear'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_loading)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_history.isEmpty)
              Text(
                'No search history',
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              )
            else
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _history.map((text) => _HistoryChip(text: text, onTap: () => _submit(text))).toList(),
              ),
          ],
        ),
      ),
    );
  }
}

class _HistoryChip extends StatelessWidget {
  const _HistoryChip({required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const h = 36.0;
    final maxWidth = MediaQuery.sizeOf(context).width * 0.7;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(h / 2),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Container(
          height: h,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(h / 2), // border-radius = 高度一半
          ),
          alignment: Alignment.center,
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium,
          ),
        ),
      ),
    );
  }
}


