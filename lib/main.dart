import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'services/search_history_service.dart';
import 'screens/search_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final preferences = await SharedPreferences.getInstance();
  final historyService = SearchHistoryService(preferences);

  runApp(SearchHistoryApp(historyService: historyService));
}

class SearchHistoryApp extends StatelessWidget {
  const SearchHistoryApp({super.key, required this.historyService});

  final SearchHistoryService historyService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Історія пошуку',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: SearchPage(historyService: historyService),
    );
  }
}
