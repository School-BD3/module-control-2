import 'package:shared_preferences/shared_preferences.dart';

/// Stores the most recent search queries on the device.
class SearchHistoryService {
  SearchHistoryService(this._preferences);

  static const String _storageKey = 'search_history';
  static const int maxItems = 10;

  final SharedPreferences _preferences;

  List<String> getAll() {
    return List<String>.unmodifiable(
      _preferences.getStringList(_storageKey) ?? <String>[],
    );
  }

  Future<void> add(String query) async {
    final normalizedQuery = query.trim();
    if (normalizedQuery.isEmpty) return;

    final history = getAll()
        .where((item) => item.toLowerCase() != normalizedQuery.toLowerCase())
        .toList();

    history.insert(0, normalizedQuery);

    if (history.length > maxItems) {
      history.removeRange(maxItems, history.length);
    }

    await _preferences.setStringList(_storageKey, history);
  }

  Future<void> remove(String query) async {
    final history = getAll()
        .where((item) => item != query)
        .toList();

    await _preferences.setStringList(_storageKey, history);
  }

  Future<void> clear() async {
    await _preferences.remove(_storageKey);
  }
}
