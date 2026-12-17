import 'dart:io';
import 'package:flutter_search_history/models/note.dart';
import 'package:flutter_search_history/repositories/notes_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory temp;
  late NotesRepository repository;
  setUp(() async { temp = await Directory.systemTemp.createTemp('notes_test_'); repository = NotesRepository(documentsDirectoryProvider: () async => temp); });
  tearDown(() async { if (await temp.exists()) await temp.delete(recursive: true); });
  Note sample({String title = 'Заголовок'}) => Note(id: '1', title: title, body: 'Текст', updatedAt: DateTime.utc(2026, 12, 17));

  test('відсутній файл означає порожній список', () async { expect(await repository.load(), isEmpty); });
  test('save створює нотатку у JSON-файлі', () async { await repository.save(sample()); final result = await repository.load(); expect(result, hasLength(1)); expect(result.first.title, 'Заголовок'); });
  test('save оновлює запис з таким самим id', () async { await repository.save(sample()); await repository.save(sample(title: 'Оновлено')); final result = await repository.load(); expect(result, hasLength(1)); expect(result.first.title, 'Оновлено'); });
  test('delete видаляє нотатку за id', () async { await repository.save(sample()); await repository.delete('1'); expect(await repository.load(), isEmpty); });
  test('пошкоджений JSON повертає зрозумілу помилку', () async { final file = File('${temp.path}${Platform.pathSeparator}notes.json'); await file.writeAsString('{ broken json'); expect(repository.load(), throwsA(isA<NotesFormatException>())); });
}
