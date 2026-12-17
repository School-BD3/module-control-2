import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_search_history/main.dart';
import 'package:flutter_search_history/repositories/notes_repository.dart';
import 'package:flutter_search_history/services/search_history_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('application opens with search and notes navigation', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(StudyUtilitiesApp(
      historyService: SearchHistoryService(preferences),
      notesRepository: NotesRepository(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Історія пошуку'), findsOneWidget);
    expect(find.text('Нотатки'), findsOneWidget);
  });
}
