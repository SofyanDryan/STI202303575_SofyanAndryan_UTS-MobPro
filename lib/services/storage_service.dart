import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/journal_entry.dart';

class StorageService {
  Future<String> _getFilePath() async {
    final dir = await getApplicationDocumentsDirectory();
    return '${dir.path}/journal_entries.json';
  }

  Future<File> _getFile() async {
    final path = await _getFilePath();
    return File(path);
  }

  Future<List<JournalEntry>> loadEntries() async {
    try {
      final file = await _getFile();
      if (!(await file.exists())) return [];
      final jsonStr = await file.readAsString();
      final List<dynamic> jsonData = jsonDecode(jsonStr);
      return jsonData.map((e) => JournalEntry.fromJson(e)).toList();
    } catch (e) {
      // jika error, kembalikan list kosong
      return [];
    }
  }

  Future<void> saveEntries(List<JournalEntry> entries) async {
    final file = await _getFile();
    final jsonStr = jsonEncode(entries.map((e) => e.toJson()).toList());
    await file.writeAsString(jsonStr);
  }

  Future<void> addEntry(JournalEntry entry) async {
    final list = await loadEntries();
    list.add(entry);
    await saveEntries(list);
  }

  Future<void> updateEntry(JournalEntry entry) async {
    final list = await loadEntries();
    final idx = list.indexWhere((e) => e.id == entry.id);
    if (idx != -1) {
      list[idx] = entry;
      await saveEntries(list);
    }
  }

  Future<void> deleteEntry(String id) async {
    final list = await loadEntries();
    list.removeWhere((e) => e.id == id);
    await saveEntries(list);
  }

  Future<String> saveImageFile(File file, String newName) async {
    final dir = await getApplicationDocumentsDirectory();
    final newPath = '${dir.path}/$newName';
    final newFile = await file.copy(newPath);
    return newFile.path;
  }
}
