import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/entities.dart';
import '../models/enums.dart';

class DatabaseService {
  DatabaseService({Database? testDb}) : _db = testDb;

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, 'scheduly.db');
    _db = await openDatabase(
      fullPath,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: createSchemaAndSeed,
    );
    return _db!;
  }

  static Future<void> createSchemaAndSeed(Database db, int version) async {
    await db.execute('''
      CREATE TABLE spaces (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        parentId INTEGER NULL REFERENCES spaces(id) ON DELETE SET NULL,
        type TEXT NOT NULL,
        name TEXT NOT NULL,
        colorKey TEXT NOT NULL,
        iconKey TEXT NOT NULL,
        archived INTEGER NOT NULL DEFAULT 0,
        createdAt INTEGER NOT NULL
      )
    ''');
    await db.execute('CREATE INDEX idx_spaces_parent ON spaces(parentId)');
    await db.execute('CREATE INDEX idx_spaces_archived ON spaces(archived)');

    await db.execute('''
      CREATE TABLE semesters (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        startDate TEXT NOT NULL,
        endDate TEXT NOT NULL,
        active INTEGER NOT NULL DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE courses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        spaceId INTEGER NOT NULL REFERENCES spaces(id) ON DELETE CASCADE,
        semesterId INTEGER NULL REFERENCES semesters(id) ON DELETE SET NULL,
        name TEXT NOT NULL,
        code TEXT NULL,
        lecturer TEXT NULL,
        room TEXT NULL,
        sks INTEGER NULL,
        colorKey TEXT NOT NULL,
        iconKey TEXT NOT NULL,
        link TEXT NULL
      )
    ''');
    await db.execute('CREATE INDEX idx_courses_space ON courses(spaceId)');
    await db.execute('CREATE INDEX idx_courses_semester ON courses(semesterId)');

    await db.execute('''
      CREATE TABLE class_sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        courseId INTEGER NOT NULL REFERENCES courses(id) ON DELETE CASCADE,
        dayOfWeek INTEGER NOT NULL,
        startTime TEXT NOT NULL,
        endTime TEXT NOT NULL,
        room TEXT NULL
      )
    ''');
    await db.execute('CREATE INDEX idx_sessions_course ON class_sessions(courseId)');
    await db.execute('CREATE INDEX idx_sessions_day ON class_sessions(dayOfWeek)');

    await db.execute('''
      CREATE TABLE divisions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        spaceId INTEGER NOT NULL REFERENCES spaces(id) ON DELETE CASCADE,
        name TEXT NOT NULL,
        colorKey TEXT NULL
      )
    ''');
    await db.execute('CREATE INDEX idx_divisions_space ON divisions(spaceId)');

    await db.execute('''
      CREATE TABLE prokers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        spaceId INTEGER NOT NULL REFERENCES spaces(id) ON DELETE CASCADE,
        divisionId INTEGER NULL REFERENCES divisions(id) ON DELETE SET NULL,
        name TEXT NOT NULL,
        description TEXT NULL,
        startDate TEXT NULL,
        endDate TEXT NULL,
        status TEXT NOT NULL DEFAULT 'RENCANA'
      )
    ''');
    await db.execute('CREATE INDEX idx_prokers_space ON prokers(spaceId)');

    await db.execute('''
      CREATE TABLE events (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        spaceId INTEGER NOT NULL REFERENCES spaces(id) ON DELETE CASCADE,
        prokerId INTEGER NULL REFERENCES prokers(id) ON DELETE SET NULL,
        title TEXT NOT NULL,
        start INTEGER NOT NULL,
        end INTEGER NULL,
        location TEXT NULL,
        type TEXT NOT NULL DEFAULT 'LAINNYA',
        notes TEXT NULL,
        repeatWeekly INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('CREATE INDEX idx_events_space ON events(spaceId)');

    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        spaceId INTEGER NOT NULL REFERENCES spaces(id) ON DELETE CASCADE,
        courseId INTEGER NULL REFERENCES courses(id) ON DELETE SET NULL,
        prokerId INTEGER NULL REFERENCES prokers(id) ON DELETE SET NULL,
        title TEXT NOT NULL,
        notes TEXT NULL,
        deadline INTEGER NULL,
        hasTime INTEGER NOT NULL DEFAULT 0,
        priority TEXT NOT NULL DEFAULT 'MEDIUM',
        status TEXT NOT NULL DEFAULT 'TODO',
        source TEXT NOT NULL DEFAULT 'MANUAL',
        assigneeLabel TEXT NULL,
        createdAt INTEGER NOT NULL,
        completedAt INTEGER NULL
      )
    ''');
    await db.execute('CREATE INDEX idx_tasks_space ON tasks(spaceId)');
    await db.execute('CREATE INDEX idx_tasks_status ON tasks(status)');

    await db.execute('''
      CREATE TABLE subtasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        taskId INTEGER NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,
        title TEXT NOT NULL,
        done INTEGER NOT NULL DEFAULT 0,
        position INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('CREATE INDEX idx_subtasks_task ON subtasks(taskId)');

    await db.execute('''
      CREATE TABLE reminders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        targetType TEXT NOT NULL,
        targetId INTEGER NOT NULL,
        triggerAt INTEGER NOT NULL,
        offsetMinutes INTEGER NOT NULL
      )
    ''');

    await seedDefaultSpaces(db);
  }

  static Future<void> seedDefaultSpaces(DatabaseExecutor db) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.insert(
      'spaces',
      Space(
        id: 1,
        type: SpaceType.pribadi,
        name: 'Pribadi',
        colorKey: 'butter',
        iconKey: 'folder',
        createdAtMs: now,
      ).toMap(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    await db.insert(
      'spaces',
      Space(
        id: 2,
        type: SpaceType.kuliah,
        name: 'Kuliah',
        colorKey: 'sky',
        iconKey: 'book',
        createdAtMs: now,
      ).toMap(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<List<Space>> getAllSpaces({bool includeArchived = false}) async {
    final db = await database;
    final rows = await db.query(
      'spaces',
      where: includeArchived ? null : 'archived = 0',
      orderBy: 'id DESC',
    );
    return rows.map(Space.fromMap).toList();
  }

  Future<int> insertSpaceWithTemplate(Space space, {String template = 'kosong'}) async {
    final db = await database;
    return db.transaction((txn) async {
      final spaceId = await txn.insert('spaces', space.toMap(includeId: false));
      final divisions = _templateDivisions(template);
      const colors = ['sky', 'mint', 'butter', 'lilac', 'pink'];
      for (var i = 0; i < divisions.length; i++) {
        await txn.insert(
          'divisions',
          Division(
            spaceId: spaceId,
            name: divisions[i],
            colorKey: colors[i % colors.length],
          ).toMap(includeId: false),
        );
      }
      return spaceId;
    });
  }

  List<String> _templateDivisions(String template) {
    switch (template.toLowerCase()) {
      case 'himpunan':
        return ['Kesekretariatan', 'Humas', 'Pendidikan', 'Minat Bakat', 'Media Kreatif'];
      case 'kepanitiaan':
        return ['Acara', 'Humas', 'Perlengkapan', 'Konsumsi', 'Pubdok'];
      case 'ukm':
        return ['Keanggotaan', 'Latihan & Program', 'Humas', 'Sarpras'];
      default:
        return const [];
    }
  }

  Future<void> deleteSpace(int id) async {
    final db = await database;
    await db.delete('spaces', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Semester>> getAllSemesters() async {
    final db = await database;
    final rows = await db.query('semesters', orderBy: 'active DESC, id DESC');
    return rows.map(Semester.fromMap).toList();
  }

  Future<Semester?> getActiveSemester() async {
    final db = await database;
    final rows = await db.query('semesters', where: 'active = 1', limit: 1);
    if (rows.isEmpty) return null;
    return Semester.fromMap(rows.first);
  }

  Future<int> saveSemester(Semester semester) async {
    final db = await database;
    return db.transaction((txn) async {
      if (semester.active) {
        await txn.update('semesters', {'active': 0});
      }
      if (semester.id > 0) {
        await txn.update(
          'semesters',
          semester.toMap(includeId: false),
          where: 'id = ?',
          whereArgs: [semester.id],
        );
        return semester.id;
      }
      return txn.insert('semesters', semester.toMap(includeId: false));
    });
  }

  Future<List<CourseWithSessions>> getCoursesWithSessions({int? semesterId}) async {
    final db = await database;
    final courseRows = semesterId == null
        ? await db.query('courses', orderBy: 'id ASC')
        : await db.query(
            'courses',
            where: 'semesterId = ? OR semesterId IS NULL',
            whereArgs: [semesterId],
            orderBy: 'id ASC',
          );
    final result = <CourseWithSessions>[];
    for (final cRow in courseRows) {
      final course = Course.fromMap(cRow);
      final sRows = await db.query(
        'class_sessions',
        where: 'courseId = ?',
        whereArgs: [course.id],
        orderBy: 'dayOfWeek ASC, startTime ASC',
      );
      result.add(
        CourseWithSessions(
          course: course,
          sessions: sRows.map(ClassSession.fromMap).toList(),
        ),
      );
    }
    return result;
  }

  Future<int> saveCourseWithSessions(Course course, List<ClassSession> sessions) async {
    final db = await database;
    return db.transaction((txn) async {
      int courseId;
      if (course.id > 0) {
        await txn.update(
          'courses',
          course.toMap(includeId: false),
          where: 'id = ?',
          whereArgs: [course.id],
        );
        courseId = course.id;
        await txn.delete('class_sessions', where: 'courseId = ?', whereArgs: [courseId]);
      } else {
        courseId = await txn.insert('courses', course.toMap(includeId: false));
      }
      for (final s in sessions) {
        await txn.insert(
          'class_sessions',
          ClassSession(
            courseId: courseId,
            dayOfWeek: s.dayOfWeek,
            startTime: s.startTime,
            endTime: s.endTime,
            room: s.room ?? course.room,
          ).toMap(includeId: false),
        );
      }
      return courseId;
    });
  }

  Future<void> deleteCourse(int courseId) async {
    final db = await database;
    await db.delete('courses', where: 'id = ?', whereArgs: [courseId]);
  }

  Future<List<TaskItem>> getAllTasks({int? spaceId}) async {
    final db = await database;
    final rows = spaceId == null
        ? await db.query('tasks', orderBy: 'createdAt DESC')
        : await db.query(
            'tasks',
            where: 'spaceId = ?',
            whereArgs: [spaceId],
            orderBy: 'createdAt DESC',
          );
    return rows.map(TaskItem.fromMap).toList();
  }

  Future<List<SubTask>> getSubTasks(int taskId) async {
    final db = await database;
    final rows = await db.query(
      'subtasks',
      where: 'taskId = ?',
      whereArgs: [taskId],
      orderBy: 'position ASC',
    );
    return rows.map(SubTask.fromMap).toList();
  }

  Future<int> saveTaskWithSubTasks(TaskItem task, List<SubTask> subTasks) async {
    final db = await database;
    return db.transaction((txn) async {
      int taskId;
      if (task.id > 0) {
        await txn.update(
          'tasks',
          task.toMap(includeId: false),
          where: 'id = ?',
          whereArgs: [task.id],
        );
        taskId = task.id;
        await txn.delete('subtasks', where: 'taskId = ?', whereArgs: [taskId]);
      } else {
        taskId = await txn.insert('tasks', task.toMap(includeId: false));
      }
      for (var i = 0; i < subTasks.length; i++) {
        await txn.insert(
          'subtasks',
          SubTask(
            taskId: taskId,
            title: subTasks[i].title,
            done: subTasks[i].done,
            position: i,
          ).toMap(includeId: false),
        );
      }
      return taskId;
    });
  }

  Future<void> updateTaskStatus(int taskId, TaskStatus status) async {
    final db = await database;
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.update(
      'tasks',
      {
        'status': status == TaskStatus.inProgress ? 'IN_PROGRESS' : status.name.toUpperCase(),
        'completedAt': status == TaskStatus.done ? now : null,
      },
      where: 'id = ?',
      whereArgs: [taskId],
    );
  }

  Future<void> toggleSubTask(int subTaskId, bool done) async {
    final db = await database;
    await db.update(
      'subtasks',
      {'done': done ? 1 : 0},
      where: 'id = ?',
      whereArgs: [subTaskId],
    );
  }

  Future<void> deleteTask(int taskId) async {
    final db = await database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [taskId]);
  }

  Future<List<Division>> getDivisions(int spaceId) async {
    final db = await database;
    final rows = await db.query('divisions', where: 'spaceId = ?', whereArgs: [spaceId]);
    return rows.map(Division.fromMap).toList();
  }

  Future<int> insertDivision(Division division) async {
    final db = await database;
    return db.insert('divisions', division.toMap(includeId: false));
  }

  Future<void> deleteDivision(int id) async {
    final db = await database;
    await db.delete('divisions', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Proker>> getProkers(int spaceId) async {
    final db = await database;
    final rows = await db.query(
      'prokers',
      where: 'spaceId = ?',
      whereArgs: [spaceId],
      orderBy: 'id DESC',
    );
    return rows.map(Proker.fromMap).toList();
  }

  Future<int> saveProker(Proker proker) async {
    final db = await database;
    if (proker.id > 0) {
      await db.update(
        'prokers',
        proker.toMap(includeId: false),
        where: 'id = ?',
        whereArgs: [proker.id],
      );
      return proker.id;
    }
    return db.insert('prokers', proker.toMap(includeId: false));
  }

  Future<void> deleteProker(int id) async {
    final db = await database;
    await db.delete('prokers', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<EventItem>> getAllEvents({int? spaceId}) async {
    final db = await database;
    final rows = spaceId == null
        ? await db.query('events', orderBy: 'start ASC')
        : await db.query(
            'events',
            where: 'spaceId = ?',
            whereArgs: [spaceId],
            orderBy: 'start ASC',
          );
    return rows.map(EventItem.fromMap).toList();
  }

  Future<int> saveEvent(EventItem event) async {
    final db = await database;
    if (event.id > 0) {
      await db.update(
        'events',
        event.toMap(includeId: false),
        where: 'id = ?',
        whereArgs: [event.id],
      );
      return event.id;
    }
    return db.insert('events', event.toMap(includeId: false));
  }

  Future<void> deleteEvent(int id) async {
    final db = await database;
    await db.delete('events', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearAllDataAndReseed() async {
    final db = await database;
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
      await seedDefaultSpaces(txn);
    });
  }
}
