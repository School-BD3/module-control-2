import 'package:flutter/material.dart';
import '../models/user.dart';
import '../repositories/users_repository.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({super.key, required this.repository});
  final UsersRepository repository;
  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  List<User> _users = [];
  bool _loading = true;
  bool _offline = false;
  String? _error;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final result = await widget.repository.loadUsers();
      if (!mounted) return;
      setState(() {
        _users = result.users;
        _offline = result.isOffline;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() { _error = error.toString(); _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Користувачі'),
      actions: [IconButton(onPressed: _loading ? null : _load,
        tooltip: 'Оновити', icon: const Icon(Icons.refresh))]),
    body: _loading
      ? const Center(child: CircularProgressIndicator())
      : _error != null
        ? Center(child: Padding(padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.cloud_off, size: 48),
              const SizedBox(height: 12),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton.icon(onPressed: _load, icon: const Icon(Icons.refresh),
                label: const Text('Повторити')),
            ])))
        : _users.isEmpty
          ? const Center(child: Text('Список користувачів порожній.'))
          : Column(children: [
              if (_offline) MaterialBanner(
                leading: const Icon(Icons.wifi_off),
                content: const Text('Офлайн-режим: показано останні збережені дані.'),
                actions: [TextButton(onPressed: _load, child: const Text('Повторити'))]),
              Expanded(child: RefreshIndicator(onRefresh: _load,
                child: ListView.separated(
                  padding: const EdgeInsets.all(16), itemCount: _users.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final user = _users[index];
                    return Card(child: ExpansionTile(
                      leading: CircleAvatar(child: Text(user.name.isEmpty ? '?' : user.name[0])),
                      title: Text(user.name), subtitle: Text('@${user.username}'),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      children: [
                        _Info(Icons.email_outlined, user.email),
                        _Info(Icons.phone_outlined, user.phone),
                        _Info(Icons.language, user.website),
                        _Info(Icons.location_on_outlined, user.address.formatted),
                      ],
                    ));
                  },
                ))),
            ]),
  );
}

class _Info extends StatelessWidget {
  const _Info(this.icon, this.value);
  final IconData icon;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Row(children: [Icon(icon, size: 18), const SizedBox(width: 10),
      Expanded(child: Text(value.isEmpty ? 'Не вказано' : value))]),
  );
}
