import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import '../models/entities.dart';
import 'database_service.dart';

class BackupService {
  final DatabaseService _dbService;

  BackupService(this._dbService);

  Future<String> exportToJson() async {
    final db = await _dbService.database;
    return db.transaction((txn) async {
      final spaces = await txn.query('spaces');
      final semesters = await txn.query('semesters');
      final courses = await txn.query('courses');
      final sessions = await txn.query('class_sessions');
      final divisions = await txn.query('divisions');
      final prokers = await txn.query('prokers');
      final events = await txn.query('events');
      final tasks = await txn.query('tasks');
      final subtasks = await txn.query('subtasks');
      final reminders = await txn.query('reminders');

      return const JsonEncoder.withIndent('  ').convert({
        'version': 1,
        'exportedAt': DateTime.now().toIso8601String(),
        'spaces': spaces,
        'semesters': semesters,
        'courses': courses,
        'classSessions': sessions,
        'divisions': divisions,
        'prokers': prokers,
        'events': events,
        'tasks': tasks,
        'subTasks': subtasks,
        'reminders': reminders,
      });
    });
  }

  Future<void> importFromJson(String rawJson) async {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Format JSON cadangan tidak valid.');
    }

    final spaces = _parseList(decoded['spaces'], Space.fromMap);
    final semesters = _parseList(decoded['semesters'], Semester.fromMap);
    final courses = _parseList(decoded['courses'], Course.fromMap);
    final sessions = _parseList(decoded['classSessions'], ClassSession.fromMap);
    final divisions = _parseList(decoded['divisions'], Division.fromMap);
    final prokers = _parseList(decoded['prokers'], Proker.fromMap);
    final events = _parseList(decoded['events'], EventItem.fromMap);
    final tasks = _parseList(decoded['tasks'], TaskItem.fromMap);
    final subtasks = _parseList(decoded['subTasks'], SubTask.fromMap);
    final reminders = _parseList(decoded['reminders'], ReminderItem.fromMap);

    final sortedSpaces = _sortSpacesTopologically(spaces);
    final db = await _dbService.database;

    await db.transaction((txn) async {
      await txn.delete('reminders');
      await txn.delete('subtasks');
      await txn.delete('tasks');
      await txn.delete('events');
      await txn.delete('prokers');
      await txn.delete('divisions');
      await txn.delete('class_sessions');
      await txn.delete('courses');
      await txn.delete('semesters');
      await txn.delete('spaces');

      if (sortedSpaces.isEmpty) {
        await DatabaseService.seedDefaultSpaces(txn);
      } else {
        for (final s in sortedSpaces) {
          await txn.insert('spaces', s.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
        }
      }
      for (final s in semesters) {
        await txn.insert('semesters', s.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (final c in courses) {
        await txn.insert('courses', c.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (final cs in sessions) {
        await txn.insert('class_sessions', cs.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (final d in divisions) {
        await txn.insert('divisions', d.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (final p in prokers) {
        await txn.insert('prokers', p.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (final e in events) {
        await txn.insert('events', e.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (final t in tasks) {
        await txn.insert('tasks', t.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (final st in subtasks) {
        await txn.insert('subtasks', st.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (final r in reminders) {
        await txn.insert('reminders', r.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }

  List<T> _parseList<T>(dynamic raw, T Function(Map<String, Object?>) fromMap) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((m) => fromMap(Map<String, Object?>.from(m)))
        .toList();
  }

  // Ensures parent spaces are inserted before child spaces to satisfy parentId FK.
  List<Space> _sortSpacesTopologically(List<Space> spaces) {
    final remaining = [...spaces];
    final insertedIds = <int>{};
    final result = <Space>[];

    while (remaining.isNotEmpty) {
      var progressed = false;
      final nextRemaining = <Space>[];
      for (final s in remaining) {
        if (s.parentId == null || insertedIds.contains(s.parentId)) {
          result.add(s);
          insertedIds.add(s.id);
          progressed = true;
        } else {
          nextRemaining.add(s);
        }
      }
      if (!progressed) {
        result.addAll(nextRemaining);
        break;
      }
      remaining
        ..clear()
        ..addAll(nextRemaining);
    }
    return result;
  }
}
