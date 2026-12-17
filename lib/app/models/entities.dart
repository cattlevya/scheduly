import 'enums.dart';

class Space {
  final int id;
  final int? parentId;
  final SpaceType type;
  final String name;
  final String colorKey;
  final String iconKey;
  final bool archived;
  final int createdAtMs;

  const Space({
    this.id = 0,
    this.parentId,
    required this.type,
    required this.name,
    this.colorKey = 'sky',
    this.iconKey = 'folder',
    this.archived = false,
    required this.createdAtMs,
  });

  Space copyWith({
    int? id,
    int? parentId,
    SpaceType? type,
    String? name,
    String? colorKey,
    String? iconKey,
    bool? archived,
    int? createdAtMs,
  }) =>
      Space(
        id: id ?? this.id,
        parentId: parentId ?? this.parentId,
        type: type ?? this.type,
        name: name ?? this.name,
        colorKey: colorKey ?? this.colorKey,
        iconKey: iconKey ?? this.iconKey,
        archived: archived ?? this.archived,
        createdAtMs: createdAtMs ?? this.createdAtMs,
      );

  Map<String, Object?> toMap({bool includeId = true}) => {
        if (includeId && id > 0) 'id': id,
        'parentId': parentId,
        'type': type.name.toUpperCase(),
        'name': name,
        'colorKey': colorKey,
        'iconKey': iconKey,
        'archived': archived ? 1 : 0,
        'createdAt': createdAtMs,
      };

  factory Space.fromMap(Map<String, Object?> m) => Space(
        id: (m['id'] as num?)?.toInt() ?? 0,
        parentId: (m['parentId'] as num?)?.toInt(),
        type: SpaceType.values.byNameOr(m['type'] as String?, SpaceType.custom),
        name: (m['name'] as String?) ?? '',
        colorKey: (m['colorKey'] as String?) ?? 'sky',
        iconKey: (m['iconKey'] as String?) ?? 'folder',
        archived: ((m['archived'] as num?)?.toInt() ?? 0) == 1,
        createdAtMs: (m['createdAt'] as num?)?.toInt() ?? 0,
      );
}

class Semester {
  final int id;
  final String name;
  final String startDateIso;
  final String endDateIso;
  final bool active;

  const Semester({
    this.id = 0,
    required this.name,
    required this.startDateIso,
    required this.endDateIso,
    this.active = true,
  });

  Semester copyWith({
    int? id,
    String? name,
    String? startDateIso,
    String? endDateIso,
    bool? active,
  }) =>
      Semester(
        id: id ?? this.id,
        name: name ?? this.name,
        startDateIso: startDateIso ?? this.startDateIso,
        endDateIso: endDateIso ?? this.endDateIso,
        active: active ?? this.active,
      );

  Map<String, Object?> toMap({bool includeId = true}) => {
        if (includeId && id > 0) 'id': id,
        'name': name,
        'startDate': startDateIso,
        'endDate': endDateIso,
        'active': active ? 1 : 0,
      };

  factory Semester.fromMap(Map<String, Object?> m) => Semester(
        id: (m['id'] as num?)?.toInt() ?? 0,
        name: (m['name'] as String?) ?? '',
        startDateIso: (m['startDate'] as String?) ?? '',
        endDateIso: (m['endDate'] as String?) ?? '',
        active: ((m['active'] as num?)?.toInt() ?? 1) == 1,
      );
}

class Course {
  final int id;
  final int spaceId;
  final int? semesterId;
  final String name;
  final String? code;
  final String? lecturer;
  final String? room;
  final int? sks;
  final String colorKey;
  final String iconKey;
  final String? link;

  const Course({
    this.id = 0,
    required this.spaceId,
    this.semesterId,
    required this.name,
    this.code,
    this.lecturer,
    this.room,
    this.sks,
    this.colorKey = 'sky',
    this.iconKey = 'book',
    this.link,
  });

  Map<String, Object?> toMap({bool includeId = true}) => {
        if (includeId && id > 0) 'id': id,
        'spaceId': spaceId,
        'semesterId': semesterId,
        'name': name,
        'code': code,
        'lecturer': lecturer,
        'room': room,
        'sks': sks,
        'colorKey': colorKey,
        'iconKey': iconKey,
        'link': link,
      };

  factory Course.fromMap(Map<String, Object?> m) => Course(
        id: (m['id'] as num?)?.toInt() ?? 0,
        spaceId: (m['spaceId'] as num?)?.toInt() ?? 2,
        semesterId: (m['semesterId'] as num?)?.toInt(),
        name: (m['name'] as String?) ?? '',
        code: m['code'] as String?,
        lecturer: m['lecturer'] as String?,
        room: m['room'] as String?,
        sks: (m['sks'] as num?)?.toInt(),
        colorKey: (m['colorKey'] as String?) ?? 'sky',
        iconKey: (m['iconKey'] as String?) ?? 'book',
        link: m['link'] as String?,
      );
}

class ClassSession {
  final int id;
  final int courseId;
  final int dayOfWeek;
  final String startTime;
  final String endTime;
  final String? room;

  const ClassSession({
    this.id = 0,
    required this.courseId,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    this.room,
  });

  int get startMinutes => _parseMinutes(startTime);
  int get endMinutes => _parseMinutes(endTime);

  static int _parseMinutes(String hhmm) {
    final parts = hhmm.split(':');
    if (parts.length < 2) return 0;
    final h = int.tryParse(parts[0]) ?? 0;
    final m = int.tryParse(parts[1]) ?? 0;
    return h * 60 + m;
  }

  Map<String, Object?> toMap({bool includeId = true}) => {
        if (includeId && id > 0) 'id': id,
        'courseId': courseId,
        'dayOfWeek': dayOfWeek,
        'startTime': startTime,
        'endTime': endTime,
        'room': room,
      };

  factory ClassSession.fromMap(Map<String, Object?> m) => ClassSession(
        id: (m['id'] as num?)?.toInt() ?? 0,
        courseId: (m['courseId'] as num?)?.toInt() ?? 0,
        dayOfWeek: (m['dayOfWeek'] as num?)?.toInt() ?? 1,
        startTime: (m['startTime'] as String?) ?? '08:00',
        endTime: (m['endTime'] as String?) ?? '09:40',
        room: m['room'] as String?,
      );
}

class CourseWithSessions {
  final Course course;
  final List<ClassSession> sessions;

  const CourseWithSessions({required this.course, required this.sessions});
}

class ClassSessionUiModel {
  final int sessionId;
  final int courseId;
  final String courseName;
  final String? courseCode;
  final String? lecturer;
  final String? room;
  final int? sks;
  final String colorKey;
  final int dayOfWeek;
  final String startTime;
  final String endTime;
  final int conflictIndex;
  final int totalConflicts;

  const ClassSessionUiModel({
    required this.sessionId,
    required this.courseId,
    required this.courseName,
    this.courseCode,
    this.lecturer,
    this.room,
    this.sks,
    required this.colorKey,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    this.conflictIndex = 0,
    this.totalConflicts = 1,
  });

  int get startMinutes => ClassSession._parseMinutes(startTime);
  int get endMinutes => ClassSession._parseMinutes(endTime);

  ClassSessionUiModel copyWith({int? conflictIndex, int? totalConflicts}) =>
      ClassSessionUiModel(
        sessionId: sessionId,
        courseId: courseId,
        courseName: courseName,
        courseCode: courseCode,
        lecturer: lecturer,
        room: room,
        sks: sks,
        colorKey: colorKey,
        dayOfWeek: dayOfWeek,
        startTime: startTime,
        endTime: endTime,
        conflictIndex: conflictIndex ?? this.conflictIndex,
        totalConflicts: totalConflicts ?? this.totalConflicts,
      );
}

class Division {
  final int id;
  final int spaceId;
  final String name;
  final String? colorKey;

  const Division({
    this.id = 0,
    required this.spaceId,
    required this.name,
    this.colorKey,
  });

  Map<String, Object?> toMap({bool includeId = true}) => {
        if (includeId && id > 0) 'id': id,
        'spaceId': spaceId,
        'name': name,
        'colorKey': colorKey,
      };

  factory Division.fromMap(Map<String, Object?> m) => Division(
        id: (m['id'] as num?)?.toInt() ?? 0,
        spaceId: (m['spaceId'] as num?)?.toInt() ?? 0,
        name: (m['name'] as String?) ?? '',
        colorKey: m['colorKey'] as String?,
      );
}

class Proker {
  final int id;
  final int spaceId;
  final int? divisionId;
  final String name;
  final String? description;
  final String? startDateIso;
  final String? endDateIso;
  final ProkerStatus status;

  const Proker({
    this.id = 0,
    required this.spaceId,
    this.divisionId,
    required this.name,
    this.description,
    this.startDateIso,
    this.endDateIso,
    this.status = ProkerStatus.rencana,
  });

  Map<String, Object?> toMap({bool includeId = true}) => {
        if (includeId && id > 0) 'id': id,
        'spaceId': spaceId,
        'divisionId': divisionId,
        'name': name,
        'description': description,
        'startDate': startDateIso,
        'endDate': endDateIso,
        'status': status.name.toUpperCase(),
      };

  factory Proker.fromMap(Map<String, Object?> m) => Proker(
        id: (m['id'] as num?)?.toInt() ?? 0,
        spaceId: (m['spaceId'] as num?)?.toInt() ?? 0,
        divisionId: (m['divisionId'] as num?)?.toInt(),
        name: (m['name'] as String?) ?? '',
        description: m['description'] as String?,
        startDateIso: m['startDate'] as String?,
        endDateIso: m['endDate'] as String?,
        status: ProkerStatus.values.byNameOr(m['status'] as String?, ProkerStatus.rencana),
      );
}

class EventItem {
  final int id;
  final int spaceId;
  final int? prokerId;
  final String title;
  final int startMs;
  final int? endMs;
  final String? location;
  final EventType type;
  final String? notes;
  final bool repeatWeekly;

  const EventItem({
    this.id = 0,
    required this.spaceId,
    this.prokerId,
    required this.title,
    required this.startMs,
    this.endMs,
    this.location,
    this.type = EventType.lainnya,
    this.notes,
    this.repeatWeekly = false,
  });

  Map<String, Object?> toMap({bool includeId = true}) => {
        if (includeId && id > 0) 'id': id,
        'spaceId': spaceId,
        'prokerId': prokerId,
        'title': title,
        'start': startMs,
        'end': endMs,
        'location': location,
        'type': type.name.toUpperCase(),
        'notes': notes,
        'repeatWeekly': repeatWeekly ? 1 : 0,
      };

  factory EventItem.fromMap(Map<String, Object?> m) => EventItem(
        id: (m['id'] as num?)?.toInt() ?? 0,
        spaceId: (m['spaceId'] as num?)?.toInt() ?? 0,
        prokerId: (m['prokerId'] as num?)?.toInt(),
        title: (m['title'] as String?) ?? '',
        startMs: (m['start'] as num?)?.toInt() ?? 0,
        endMs: (m['end'] as num?)?.toInt(),
        location: m['location'] as String?,
        type: EventType.values.byNameOr(m['type'] as String?, EventType.lainnya),
        notes: m['notes'] as String?,
        repeatWeekly: ((m['repeatWeekly'] as num?)?.toInt() ?? 0) == 1,
      );
}

class TaskItem {
  final int id;
  final int spaceId;
  final int? courseId;
  final int? prokerId;
  final String title;
  final String? notes;
  final int? deadlineMs;
  final bool hasTime;
  final TaskPriority priority;
  final TaskStatus status;
  final TaskSource source;
  final String? assigneeLabel;
  final int createdAtMs;
  final int? completedAtMs;

  const TaskItem({
    this.id = 0,
    required this.spaceId,
    this.courseId,
    this.prokerId,
    required this.title,
    this.notes,
    this.deadlineMs,
    this.hasTime = false,
    this.priority = TaskPriority.medium,
    this.status = TaskStatus.todo,
    this.source = TaskSource.manual,
    this.assigneeLabel,
    required this.createdAtMs,
    this.completedAtMs,
  });

  TaskItem copyWith({
    int? id,
    int? spaceId,
    int? courseId,
    int? prokerId,
    String? title,
    String? notes,
    int? deadlineMs,
    bool? hasTime,
    TaskPriority? priority,
    TaskStatus? status,
    TaskSource? source,
    String? assigneeLabel,
    int? createdAtMs,
    int? completedAtMs,
  }) =>
      TaskItem(
        id: id ?? this.id,
        spaceId: spaceId ?? this.spaceId,
        courseId: courseId ?? this.courseId,
        prokerId: prokerId ?? this.prokerId,
        title: title ?? this.title,
        notes: notes ?? this.notes,
        deadlineMs: deadlineMs ?? this.deadlineMs,
        hasTime: hasTime ?? this.hasTime,
        priority: priority ?? this.priority,
        status: status ?? this.status,
        source: source ?? this.source,
        assigneeLabel: assigneeLabel ?? this.assigneeLabel,
        createdAtMs: createdAtMs ?? this.createdAtMs,
        completedAtMs: completedAtMs ?? this.completedAtMs,
      );

  Map<String, Object?> toMap({bool includeId = true}) => {
        if (includeId && id > 0) 'id': id,
        'spaceId': spaceId,
        'courseId': courseId,
        'prokerId': prokerId,
        'title': title,
        'notes': notes,
        'deadline': deadlineMs,
        'hasTime': hasTime ? 1 : 0,
        'priority': priority.name.toUpperCase(),
        'status': status == TaskStatus.inProgress ? 'IN_PROGRESS' : status.name.toUpperCase(),
        'source': source == TaskSource.aiScan
            ? 'AI_SCAN'
            : source == TaskSource.campusSync
                ? 'CAMPUS_SYNC'
                : 'MANUAL',
        'assigneeLabel': assigneeLabel,
        'createdAt': createdAtMs,
        'completedAt': completedAtMs,
      };

  factory TaskItem.fromMap(Map<String, Object?> m) => TaskItem(
        id: (m['id'] as num?)?.toInt() ?? 0,
        spaceId: (m['spaceId'] as num?)?.toInt() ?? 1,
        courseId: (m['courseId'] as num?)?.toInt(),
        prokerId: (m['prokerId'] as num?)?.toInt(),
        title: (m['title'] as String?) ?? '',
        notes: m['notes'] as String?,
        deadlineMs: (m['deadline'] as num?)?.toInt(),
        hasTime: ((m['hasTime'] as num?)?.toInt() ?? 0) == 1,
        priority: TaskPriority.values.byNameOr(m['priority'] as String?, TaskPriority.medium),
        status: TaskStatus.values.byNameOr(m['status'] as String?, TaskStatus.todo),
        source: TaskSource.values.byNameOr(m['source'] as String?, TaskSource.manual),
        assigneeLabel: m['assigneeLabel'] as String?,
        createdAtMs: (m['createdAt'] as num?)?.toInt() ?? 0,
        completedAtMs: (m['completedAt'] as num?)?.toInt(),
      );
}

class SubTask {
  final int id;
  final int taskId;
  final String title;
  final bool done;
  final int position;

  const SubTask({
    this.id = 0,
    required this.taskId,
    required this.title,
    this.done = false,
    this.position = 0,
  });

  Map<String, Object?> toMap({bool includeId = true}) => {
        if (includeId && id > 0) 'id': id,
        'taskId': taskId,
        'title': title,
        'done': done ? 1 : 0,
        'position': position,
      };

  factory SubTask.fromMap(Map<String, Object?> m) => SubTask(
        id: (m['id'] as num?)?.toInt() ?? 0,
        taskId: (m['taskId'] as num?)?.toInt() ?? 0,
        title: (m['title'] as String?) ?? '',
        done: ((m['done'] as num?)?.toInt() ?? 0) == 1,
        position: (m['position'] as num?)?.toInt() ?? 0,
      );
}

class ReminderItem {
  final int id;
  final ReminderTargetType targetType;
  final int targetId;
  final int triggerAtMs;
  final int offsetMinutes;

  const ReminderItem({
    this.id = 0,
    required this.targetType,
    required this.targetId,
    required this.triggerAtMs,
    required this.offsetMinutes,
  });

  Map<String, Object?> toMap({bool includeId = true}) => {
        if (includeId && id > 0) 'id': id,
        'targetType': targetType == ReminderTargetType.classSession
            ? 'CLASS_SESSION'
            : targetType.name.toUpperCase(),
        'targetId': targetId,
        'triggerAt': triggerAtMs,
        'offsetMinutes': offsetMinutes,
      };

  factory ReminderItem.fromMap(Map<String, Object?> m) => ReminderItem(
        id: (m['id'] as num?)?.toInt() ?? 0,
        targetType: ReminderTargetType.values.byNameOr(
          m['targetType'] as String?,
          ReminderTargetType.task,
        ),
        targetId: (m['targetId'] as num?)?.toInt() ?? 0,
        triggerAtMs: (m['triggerAt'] as num?)?.toInt() ?? 0,
        offsetMinutes: (m['offsetMinutes'] as num?)?.toInt() ?? 30,
      );
}

class TaskUiModel {
  final TaskItem task;
  final String spaceName;
  final String spaceColorKey;
  final List<SubTask> subTasks;
  final DeadlineGroup group;

  const TaskUiModel({
    required this.task,
    required this.spaceName,
    required this.spaceColorKey,
    required this.subTasks,
    required this.group,
  });
}
