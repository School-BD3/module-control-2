import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_search_history/services/search_history_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences preferences;
  late SearchHistoryService service;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
    service = SearchHistoryService(preferences);
  });

  test('adds a query to the beginning of history', () async {
    await service.add('Flutter');
    await service.add('Dart');

    expect(service.getAll(), ['Dart', 'Flutter']);
  });

  test('ignores empty and whitespace-only queries', () async {
    await service.add('');
    await service.add('   ');

    expect(service.getAll(), isEmpty);
  });

  test('moves duplicate query to the top without duplicating it', () async {
    await service.add('Flutter');
    await service.add('Dart');
    await service.add('flutter');

    expect(service.getAll(), ['flutter', 'Dart']);
  });

  test('keeps no more than ten queries', () async {
    for (var i = 1; i <= 12; i++) {
      await service.add('Query $i');
    }

    expect(service.getAll(), hasLength(10));
    expect(service.getAll().first, 'Query 12');
    expect(service.getAll().last, 'Query 3');
  });

  test('removes only the selected query', () async {
    await service.add('Flutter');
    await service.add('Dart');

    await service.remove('Flutter');

    expect(service.getAll(), ['Dart']);
  });

  test('clears the complete history', () async {
    await service.add('Flutter');
    await service.clear();

    expect(service.getAll(), isEmpty);
  });
}
