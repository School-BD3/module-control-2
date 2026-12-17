import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class UsersRepositoryException implements Exception {
  const UsersRepositoryException(this.message);
  final String message;
  @override
  String toString() => message;
}

class UsersResult {
  const UsersResult({required this.users, required this.isOffline});
  final List<User> users;
  final bool isOffline;
}

class UsersRepository {
  UsersRepository({required http.Client client, required SharedPreferences preferences,
    Uri? endpoint, Duration timeout = const Duration(seconds: 5)})
      : _client = client, _preferences = preferences,
        _endpoint = endpoint ?? Uri.parse('https://jsonplaceholder.typicode.com/users'),
        _timeout = timeout;

  static const _cacheKey = 'cached_users';
  final http.Client _client;
  final SharedPreferences _preferences;
  final Uri _endpoint;
  final Duration _timeout;

  Future<UsersResult> loadUsers() async {
    try {
      final response = await _client.get(_endpoint).timeout(_timeout);
      if (response.statusCode != 200) {
        throw UsersRepositoryException('Сервер повернув HTTP ${response.statusCode}.');
      }
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! List) {
        throw const UsersRepositoryException('Сервер повернув дані невідомого формату.');
      }
      final users = decoded.map((item) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException('Некоректний запис користувача.');
        }
        return User.fromJson(item);
      }).toList();
      await _preferences.setString(_cacheKey,
          jsonEncode(users.map((user) => user.toJson()).toList()));
      return UsersResult(users: users, isOffline: false);
    } catch (error) {
      final cached = _readCache();
      if (cached.isNotEmpty) return UsersResult(users: cached, isOffline: true);
      if (error is UsersRepositoryException) rethrow;
      if (error is FormatException) {
        throw UsersRepositoryException('Помилка формату відповіді: ${error.message}');
      }
      throw UsersRepositoryException(
        'Не вдалося завантажити користувачів. Перевірте Інтернет. Деталі: $error');
    }
  }

  List<User> _readCache() {
    final raw = _preferences.getString(_cacheKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final data = jsonDecode(raw);
      if (data is! List) return [];
      return data.whereType<Map<String, dynamic>>().map(User.fromJson).toList();
    } catch (_) {
      return [];
    }
  }

  void dispose() => _client.close();
}
