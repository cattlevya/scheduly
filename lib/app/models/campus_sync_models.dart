import 'enums.dart';

enum CampusPortal {
  eldiru(
    displayName: 'eLDirU UNSOED',
    loginUrl: 'https://eldiru.unsoed.ac.id/my/',
    subtitle: 'Tarik daftar mata kuliah dan tenggat tugas Moodle',
  ),
  sia(
    displayName: 'SIA Akademik UNSOED',
    loginUrl: 'https://sia.akademik.unsoed.ac.id',
    subtitle: 'Tarik jadwal kuliah KRS dan profil KTM',
  ),
  teraversa(
    displayName: 'Teraversa UNSOED',
    loginUrl: 'https://account.unsoed.ac.id/login',
    subtitle: 'Login SSO UNSOED untuk nama, NIM, prodi, dan jadwal',
  );

  final String displayName;
  final String loginUrl;
  final String subtitle;

  const CampusPortal({
    required this.displayName,
    required this.loginUrl,
    required this.subtitle,
  });

  static const String accountLoginUrl = 'https://account.unsoed.ac.id/login';
  static const String teraversaRedirectUrl = 'https://teraversa.unsoed.ac.id/auth/unsoed/redirect';
  static const String teraversaHomeUrl = 'https://teraversa.unsoed.ac.id/mobile/homemhs';
  static const String eldiruMyUrl = 'https://eldiru.unsoed.ac.id/my/';
  static const String eldiruCasLoginUrl = 'https://eldiru.unsoed.ac.id/login/index.php?authCAS=CAS';
}

class SyncedProfileCandidate {
  final String? name;
  final String? nim;
  final String? major;
  final String university;
  final String? semester;

  const SyncedProfileCandidate({
    this.name,
    this.nim,
    this.major,
    this.university = 'Universitas Jenderal Soedirman',
    this.semester,
  });
}

class SyncedCourseCandidate {
  final String id;
  final String name;
  final String? code;
  final String? classGroup;
  final int? dayOfWeek;
  final String? startTime;
  final String? endTime;
  final String? room;
  final String? lecturer;
  final int? sks;
  final bool selected;

  const SyncedCourseCandidate({
    required this.id,
    required this.name,
    this.code,
    this.classGroup,
    this.dayOfWeek,
    this.startTime,
    this.endTime,
    this.room,
    this.lecturer,
    this.sks,
    this.selected = true,
  });

  SyncedCourseCandidate copyWith({bool? selected}) => SyncedCourseCandidate(
        id: id,
        name: name,
        code: code,
        classGroup: classGroup,
        dayOfWeek: dayOfWeek,
        startTime: startTime,
        endTime: endTime,
        room: room,
        lecturer: lecturer,
        sks: sks,
        selected: selected ?? this.selected,
      );
}

class SyncedTaskCandidate {
  final String id;
  final String title;
  final String? courseName;
  final int? deadlineEpochMs;
  final String? notes;
  final TaskPriority priority;
  final bool selected;

  const SyncedTaskCandidate({
    required this.id,
    required this.title,
    this.courseName,
    this.deadlineEpochMs,
    this.notes,
    this.priority = TaskPriority.medium,
    this.selected = true,
  });

  SyncedTaskCandidate copyWith({bool? selected}) => SyncedTaskCandidate(
        id: id,
        title: title,
        courseName: courseName,
        deadlineEpochMs: deadlineEpochMs,
        notes: notes,
        priority: priority,
        selected: selected ?? this.selected,
      );
}

class CampusSyncBundle {
  final CampusPortal portal;
  final bool sessionExpired;
  final SyncedProfileCandidate? profile;
  final List<SyncedCourseCandidate> courses;
  final List<SyncedTaskCandidate> tasks;

  const CampusSyncBundle({
    required this.portal,
    this.sessionExpired = false,
    this.profile,
    this.courses = const [],
    this.tasks = const [],
  });
}
