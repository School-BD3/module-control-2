import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_search_history/repositories/users_repository.dart';

void main() {
  const sample = {
    'id': 1, 'name': 'Leanne Graham', 'username': 'Bret',
    'email': 'Sincere@april.biz', 'phone': '123', 'website': 'example.com',
    'address': {'street': 'Kulas Light', 'suite': 'Apt. 556',
      'city': 'Gwenborough', 'zipcode': '92998-3874'}
  };

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('успішна відповідь завантажується та кешується', () async {
    final prefs = await SharedPreferences.getInstance();
    final client = MockClient((_) async =>
      http.Response(jsonEncode([sample]), 200));
    final repo = UsersRepository(client: client, preferences: prefs);
    final result = await repo.loadUsers();
    expect(result.users.single.name, 'Leanne Graham');
    expect(result.users.single.address.city, 'Gwenborough');
    expect(result.isOffline, isFalse);
    expect(prefs.getString('cached_users'), isNotNull);
    repo.dispose();
  });

  test('HTTP 500 використовує кеш', () async {
    SharedPreferences.setMockInitialValues({'cached_users': jsonEncode([sample])});
    final prefs = await SharedPreferences.getInstance();
    final repo = UsersRepository(
      client: MockClient((_) async => http.Response('error', 500)),
      preferences: prefs);
    final result = await repo.loadUsers();
    expect(result.users, hasLength(1));
    expect(result.isOffline, isTrue);
    repo.dispose();
  });

  test('HTTP 500 без кешу повертає помилку', () async {
    final prefs = await SharedPreferences.getInstance();
    final repo = UsersRepository(
      client: MockClient((_) async => http.Response('error', 500)),
      preferences: prefs);
    await expectLater(repo.loadUsers(), throwsA(isA<UsersRepositoryException>()));
    repo.dispose();
  });
}
