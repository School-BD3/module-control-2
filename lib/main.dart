// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'repositories/notes_repository.dart';
import 'screens/notes_page.dart';
import 'screens/search_page.dart';
import 'screens/users_page.dart';
import 'repositories/users_repository.dart';
import 'services/search_history_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  runApp(StudyUtilitiesApp(
    historyService: SearchHistoryService(preferences),
    notesRepository: NotesRepository(),
    usersRepository: UsersRepository(client: http.Client(), preferences: preferences),
  ));
}

class StudyUtilitiesApp extends StatelessWidget {
  const StudyUtilitiesApp({super.key, required this.historyService, required this.notesRepository, required this.usersRepository});
  final SearchHistoryService historyService;
  final NotesRepository notesRepository;
  final UsersRepository usersRepository;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Мої інструменти', debugShowCheckedModeBanner: false,
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo), useMaterial3: true),
    home: MainNavigation(historyService: historyService, notesRepository: notesRepository, usersRepository: usersRepository),
  );
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key, required this.historyService, required this.notesRepository, required this.usersRepository});
  final SearchHistoryService historyService;
  final NotesRepository notesRepository;
  final UsersRepository usersRepository;
  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _index = 0;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: IndexedStack(index: _index, children: [
      SearchPage(historyService: widget.historyService),
      NotesPage(repository: widget.notesRepository),
      UsersPage(repository: widget.usersRepository),
    ]),
    bottomNavigationBar: NavigationBar(selectedIndex: _index, onDestinationSelected: (i) => setState(() => _index = i), destinations: const [
      NavigationDestination(icon: Icon(Icons.search), label: 'Пошук'),
      NavigationDestination(icon: Icon(Icons.note_alt_outlined), selectedIcon: Icon(Icons.note_alt), label: 'Нотатки'),
      NavigationDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people), label: 'Користувачі'),
    ]),
  );
}
