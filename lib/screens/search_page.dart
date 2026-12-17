// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import '../services/search_history_service.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key, required this.historyService});

  final SearchHistoryService historyService;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _controller = TextEditingController();
  List<String> _history = <String>[];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  void _loadHistory() {
    setState(() {
      _history = widget.historyService.getAll();
    });
  }

  Future<void> _submitSearch([String? value]) async {
    final query = (value ?? _controller.text).trim();
    if (query.isEmpty) return;

    await widget.historyService.add(query);
    if (!mounted) return;

    _controller.clear();
    _loadHistory();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Запит додано: $query')),
    );
  }

  Future<void> _removeQuery(String query) async {
    await widget.historyService.remove(query);
    _loadHistory();
  }

  Future<void> _clearHistory() async {
    await widget.historyService.clear();
    _loadHistory();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Історія пошуку'),
        actions: [
          if (_history.isNotEmpty)
            IconButton(
              tooltip: 'Очистити історію',
              onPressed: _clearHistory,
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onSubmitted: _submitSearch,
              decoration: InputDecoration(
                labelText: 'Введіть пошуковий запит',
                hintText: 'Наприклад, Flutter',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  tooltip: 'Додати запит',
                  onPressed: _submitSearch,
                  icon: const Icon(Icons.arrow_forward),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Останні запити',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Text('${_history.length}/${SearchHistoryService.maxItems}'),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _history.isEmpty
                  ? const Center(
                      child: Text('Історія пошуку поки що порожня'),
                    )
                  : ListView.separated(
                      itemCount: _history.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final query = _history[index];
                        return ListTile(
                          leading: const Icon(Icons.history),
                          title: Text(query),
                          onTap: () => _submitSearch(query),
                          trailing: IconButton(
                            tooltip: 'Видалити запит',
                            icon: const Icon(Icons.close),
                            onPressed: () => _removeQuery(query),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
