import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/note.dart';

class NotesFormatException implements Exception {
  const NotesFormatException(this.message);
  final String message;
  @override
  String toString() => message;
}

class NotesRepository {
  NotesRepository({Future<Directory> Function()? documentsDirectoryProvider})
      : _directoryProvider = documentsDirectoryProvider ?? getApplicationDocumentsDirectory;
  final Future<Directory> Function() _directoryProvider;
  static const _fileName = 'notes.json';

  Future<File> _file() async {
    final directory = await _directoryProvider();
    return File('${directory.path}${Platform.pathSeparator}$_fileName');
  }

  Future<List<Note>> load() async {
    final file = await _file();
    if (!await file.exists()) return <Note>[];
    try {
      final contents = await file.readAsString();
      if (contents.trim().isEmpty) return <Note>[];
      final decoded = jsonDecode(contents);
      if (decoded is! List) throw const FormatException('Очікувався JSON-масив нотаток.');
      return decoded.map((item) {
        if (item is! Map<String, dynamic>) throw const FormatException('Один із записів не є JSON-об’єктом.');
        return Note.fromJson(item);
      }).toList();
    } on FormatException catch (error) {
      throw NotesFormatException('Не вдалося прочитати файл нотаток: ${error.message}. Перевірте або відновіть файл notes.json.');
    }
  }

  Future<void> save(Note note) async {
    final notes = await load();
    final index = notes.indexWhere((item) => item.id == note.id);
    if (index == -1) { notes.insert(0, note); } else { notes[index] = note; }
    await _write(notes);
  }

  Future<void> delete(String id) async {
    final notes = await load();
    notes.removeWhere((note) => note.id == id);
    await _write(notes);
  }

  Future<void> _write(List<Note> notes) async {
    final file = await _file();
    await file.parent.create(recursive: true);
    final json = const JsonEncoder.withIndent('  ').convert(notes.map((n) => n.toJson()).toList());
    await file.writeAsString(json, flush: true);
  }
}
