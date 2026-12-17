// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_search_history/screens/search_page.dart';
import 'package:flutter_search_history/services/search_history_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('entered query appears in search history', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final service = SearchHistoryService(preferences);

    await tester.pumpWidget(
      MaterialApp(home: SearchPage(historyService: service)),
    );

    await tester.enterText(
      find.byType(TextField),
      'Flutter testing',
    );
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    expect(find.text('Flutter testing'), findsOneWidget);
    expect(service.getAll(), contains('Flutter testing'));
  });
}
