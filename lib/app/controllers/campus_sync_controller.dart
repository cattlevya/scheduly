import 'package:get/get.dart';
import '../models/campus_sync_models.dart';
import '../models/entities.dart';
import '../models/enums.dart';
import '../services/campus_web_extractors.dart';
import '../services/database_service.dart';
import '../services/moodle_eldiru_service.dart';
import '../services/settings_service.dart';
import 'main_controller.dart';
import 'onboarding_controller.dart';

class CampusSyncController extends GetxController {
  final DatabaseService db;
  final SettingsService settingsService;
  final MoodleEldiruService moodleService;
  final MainController mainController;

  CampusSyncController({
    required this.db,
    required this.settingsService,
    required this.moodleService,
    required this.mainController,
  });

  final portal = CampusPortal.eldiru.obs;
  final currentUrl = CampusPortal.eldiruMyUrl.obs;
  final isExtracting = false.obs;
  final statusMessage = RxnString();
  final errorMessage = RxnString();
  final sessionExpiredPrompt = false.obs;
  final bundle = Rxn<CampusSyncBundle>();
  final courses = <SyncedCourseCandidate>[].obs;
  final tasks = <SyncedTaskCandidate>[].obs;

  void initPortal(CampusPortal p) {
    portal.value = p;
    currentUrl.value = p.loginUrl;
    bundle.value = null;
    courses.clear();
    tasks.clear();
    errorMessage.value = null;
    statusMessage.value = null;
    sessionExpiredPrompt.value = false;
  }

  Future<void> onWebPayloadReceived(String rawJson) async {
    isExtracting.value = false;
    try {
      final parsed = CampusWebExtractors.parseWebExtractionJson(portal.value, rawJson);
      if (parsed.sessionExpired) {
        sessionExpiredPrompt.value = true;
        statusMessage.value =
            'Sesi portal kedaluwarsa. Silakan login terlebih dahulu lalu ketuk Ambil Data Sekarang.';
        return;
      }

      sessionExpiredPrompt.value = false;
      bundle.value = parsed;
      courses.value = parsed.courses;
      tasks.value = parsed.tasks;

      if (parsed.profile != null) {
        final cur = await settingsService.load();
        final p = parsed.profile!;
        await settingsService.saveProfile(
          name: p.name ?? cur.userName,
          nim: p.nim ?? cur.userNim,
          major: p.major ?? cur.userMajor,
          semester: p.semester ?? cur.userSemester,
          university: p.university,
          cardColorKey: cur.cardColorKey,
        );
      }

      await settingsService.setPortalStatus(
        teraversa: portal.value == CampusPortal.teraversa ? true : null,
        eldiru: portal.value == CampusPortal.eldiru ? true : null,
      );
      if (Get.isRegistered<OnboardingController>()) {
        await Get.find<OnboardingController>().syncFromSettings();
      }
      await mainController.reloadSettings();

      statusMessage.value =
          'Ditemukan ${parsed.courses.length} matkul/sesi dan ${parsed.tasks.length} tugas.';
    } catch (e) {
      errorMessage.value = 'Gagal membaca data portal: $e';
    }
  }

  Future<void> syncWithTokenOrIcal({String? token, String? icalUrl}) async {
    isExtracting.value = true;
    errorMessage.value = null;
    try {
      await settingsService.saveEldiruCredentials(token: token, icalUrl: icalUrl);
      CampusSyncBundle res;
      if (token != null && token.trim().isNotEmpty) {
        res = await moodleService.syncWithToken(token.trim());
      } else if (icalUrl != null && icalUrl.trim().isNotEmpty) {
        res = await moodleService.syncWithIcsUrl(icalUrl.trim());
      } else {
        throw Exception('Masukkan Token Moodle atau URL iCal terlebih dahulu.');
      }

      bundle.value = res;
      courses.value = res.courses;
      tasks.value = res.tasks;
      await settingsService.setPortalStatus(eldiru: true);
      await mainController.reloadSettings();
      statusMessage.value =
          'Berhasil menarik ${res.courses.length} matkul dan ${res.tasks.length} tugas.';
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isExtracting.value = false;
    }
  }

  void toggleCourse(String id) {
    courses.value = courses
        .map((c) => c.id == id ? c.copyWith(selected: !c.selected) : c)
        .toList();
  }

  void toggleTask(String id) {
    tasks.value = tasks
        .map((t) => t.id == id ? t.copyWith(selected: !t.selected) : t)
        .toList();
  }

  Future<int> saveSelectedToDatabase() async {
    final activeSem = await db.getActiveSemester();
    final existingCourses = await db.getCoursesWithSessions(semesterId: activeSem?.id);
    final existingTasks = await db.getAllTasks();
    var savedCount = 0;

    // Group selected course candidates by normalized course name so multiple sessions merge cleanly.
    final groupedCourses = <String, List<SyncedCourseCandidate>>{};
    for (final c in courses.where((c) => c.selected)) {
      groupedCourses.putIfAbsent(c.name.trim().toLowerCase(), () => []).add(c);
    }

    const palette = ['sky', 'mint', 'butter', 'lilac', 'pink'];
    var colorIdx = existingCourses.length;

    for (final entry in groupedCourses.entries) {
      final first = entry.value.first;
      final alreadyExists = existingCourses.any(
        (ex) => ex.course.name.trim().toLowerCase() == entry.key,
      );
      if (alreadyExists) continue;

      final sessions = entry.value
          .where((c) => c.dayOfWeek != null && c.startTime != null && c.endTime != null)
          .map(
            (c) => ClassSession(
              courseId: 0,
              dayOfWeek: c.dayOfWeek!,
              startTime: c.startTime!,
              endTime: c.endTime!,
              room: c.room,
            ),
          )
          .toList();

      await db.saveCourseWithSessions(
        Course(
          spaceId: 2,
          semesterId: activeSem?.id,
          name: first.name,
          code: first.code,
          lecturer: first.lecturer,
          room: first.room,
          sks: first.sks ?? 2,
          colorKey: palette[colorIdx % palette.length],
        ),
        sessions,
      );
      colorIdx++;
      savedCount++;
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    for (final t in tasks.where((t) => t.selected)) {
      final dup = existingTasks.any(
        (ex) => ex.title.trim().toLowerCase() == t.title.trim().toLowerCase(),
      );
      if (dup) continue;
      await db.saveTaskWithSubTasks(
        TaskItem(
          spaceId: 2,
          title: t.title,
          notes: t.notes ?? (t.courseName != null ? 'Matkul: ${t.courseName}' : null),
          deadlineMs: t.deadlineEpochMs,
          hasTime: t.deadlineEpochMs != null,
          priority: t.priority,
          source: TaskSource.campusSync,
          createdAtMs: now,
        ),
        const [],
      );
      savedCount++;
    }

    await mainController.refreshAllData();
    return savedCount;
  }
}
