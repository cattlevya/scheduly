import 'package:get/get.dart';
import '../core/utils/schedule_conflict_util.dart';
import '../models/entities.dart';
import '../services/database_service.dart';
import 'main_controller.dart';

class ScheduleController extends GetxController {
  final DatabaseService db;
  final MainController mainController;

  ScheduleController({required this.db, required this.mainController});

  final isWeekMode = false.obs;
  final selectedDate = DateTime.now().obs;
  final semesters = <Semester>[].obs;
  final activeSemester = Rxn<Semester>();
  final allSessions = <ClassSessionUiModel>[].obs;
  final daySessions = <ClassSessionUiModel>[].obs;
  final isSaving = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  void toggleMode(bool week) => isWeekMode.value = week;

  void selectDate(DateTime date) {
    selectedDate.value = DateTime(date.year, date.month, date.day);
    _filterForDay();
  }

  Future<void> loadData() async {
    semesters.value = await db.getAllSemesters();
    activeSemester.value = await db.getActiveSemester();
    final courses = await db.getCoursesWithSessions(semesterId: activeSemester.value?.id);
    final flat = <ClassSessionUiModel>[];
    for (final c in courses) {
      for (final s in c.sessions) {
        flat.add(
          ClassSessionUiModel(
            sessionId: s.id,
            courseId: c.course.id,
            courseName: c.course.name,
            courseCode: c.course.code,
            lecturer: c.course.lecturer,
            room: s.room ?? c.course.room,
            sks: c.course.sks,
            colorKey: c.course.colorKey,
            dayOfWeek: s.dayOfWeek,
            startTime: s.startTime,
            endTime: s.endTime,
          ),
        );
      }
    }
    allSessions.value = ScheduleConflictUtil.calculateConflicts(flat);
    _filterForDay();
  }

  void _filterForDay() {
    final dow = selectedDate.value.weekday;
    daySessions.value = allSessions.where((s) => s.dayOfWeek == dow).toList();
  }

  Future<String?> saveCourse({
    int courseId = 0,
    required String name,
    String? code,
    String? room,
    String? lecturer,
    int? sks,
    required String colorKey,
    required List<ClassSession> sessions,
  }) async {
    if (name.trim().isEmpty) return 'Nama mata kuliah wajib diisi.';
    if (sessions.isEmpty) return 'Minimal satu sesi kelas harus ditambahkan.';
    if (isSaving.value) return null;

    isSaving.value = true;
    try {
      await db.saveCourseWithSessions(
        Course(
          id: courseId,
          spaceId: 2,
          semesterId: activeSemester.value?.id,
          name: name.trim(),
          code: code?.trim().isEmpty ?? true ? null : code!.trim(),
          room: room?.trim().isEmpty ?? true ? null : room!.trim(),
          lecturer: lecturer?.trim().isEmpty ?? true ? null : lecturer!.trim(),
          sks: sks,
          colorKey: colorKey,
        ),
        sessions,
      );
      await mainController.refreshAllData();
      return null;
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> deleteCourse(int courseId) async {
    await db.deleteCourse(courseId);
    await mainController.refreshAllData();
  }

  Future<String?> saveSemester({
    int id = 0,
    required String name,
    required DateTime startDate,
    required DateTime endDate,
    required bool makeActive,
  }) async {
    if (name.trim().isEmpty) return 'Nama semester wajib diisi.';
    if (endDate.isBefore(startDate)) {
      return 'Tanggal berakhir harus setelah tanggal mulai.';
    }
    await db.saveSemester(
      Semester(
        id: id,
        name: name.trim(),
        startDateIso: _iso(startDate),
        endDateIso: _iso(endDate),
        active: makeActive,
      ),
    );
    await mainController.refreshAllData();
    return null;
  }

  String _iso(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
}
