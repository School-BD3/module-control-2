import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_search_history/main.dart';
import 'package:flutter_search_history/repositories/notes_repository.dart';
import 'package:flutter_search_history/repositories/users_repository.dart';
import 'package:flutter_search_history/services/search_history_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('application opens with search, notes and users navigation',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final usersRepository = UsersRepository(
      client: MockClient((_) async => http.Response('[]', 200)),
      preferences: preferences,
    );

    await tester.pumpWidget(StudyUtilitiesApp(
      historyService: SearchHistoryService(preferences),
      notesRepository: NotesRepository(),
      usersRepository: usersRepository,
    ));
    // Не використовуємо pumpAndSettle(): екран користувачів містить
    // CircularProgressIndicator, який може постійно планувати нові кадри.
    // Кілька обмежених кадрів достатньо для побудови початкового інтерфейсу
    // та завершення коротких асинхронних операцій із тестовими залежностями.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump();

    expect(find.text('Історія пошуку'), findsOneWidget);
    expect(find.text('Нотатки'), findsOneWidget);
    expect(find.text('Користувачі'), findsOneWidget);

    usersRepository.dispose();
  });
}
