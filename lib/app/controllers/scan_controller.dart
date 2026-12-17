import 'dart:typed_data';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../core/utils/duplicate_detector_util.dart';
import '../models/entities.dart';
import '../models/enums.dart';
import '../models/scan_candidate_models.dart';
import '../services/database_service.dart';
import '../services/gemini_scan_service.dart';
import '../services/settings_service.dart';
import 'main_controller.dart';

class ScanController extends GetxController {
  final DatabaseService db;
  final SettingsService settingsService;
  final GeminiScanService geminiService;
  final MainController mainController;

  ScanController({
    required this.db,
    required this.settingsService,
    required this.geminiService,
    required this.mainController,
  });

  final spaces = <Space>[].obs;
  final selectedSpaceId = 2.obs;
  final pickedFiles = <XFile>[].obs;
  final isAnalyzing = false.obs;
  final errorMessage = RxnString();
  final scheduleCandidates = <ScanScheduleCandidate>[].obs;
  final taskCandidates = <ScanTaskCandidate>[].obs;
  final warnings = <String>[].obs;

  final ImagePicker _picker = ImagePicker();

  @override
  void onInit() {
    super.onInit();
    loadSpaces();
  }

  Future<void> loadSpaces() async {
    spaces.value = await db.getAllSpaces();
  }

  Future<void> pickImages() async {
    errorMessage.value = null;
    final files = await _picker.pickMultiImage(imageQuality: 85, maxWidth: 1600);
    if (files.isEmpty) return;
    pickedFiles.value = files.take(5).toList();
  }

  void clearSelection() {
    pickedFiles.clear();
    errorMessage.value = null;
  }

  Future<bool> analyzeImages() async {
    if (pickedFiles.isEmpty) {
      errorMessage.value = 'Pilih minimal satu gambar terlebih dahulu.';
      return false;
    }
    final s = await settingsService.load();
    final key = s.geminiApiKey?.trim() ?? '';
    if (key.isEmpty) {
      errorMessage.value =
          'API key Gemini belum diatur. Simpan API key di Pengaturan terlebih dahulu.';
      return false;
    }

    isAnalyzing.value = true;
    errorMessage.value = null;
    try {
      final bytesList = <Uint8List>[];
      for (final f in pickedFiles) {
        bytesList.add(await f.readAsBytes());
      }
      final sp = spaces.firstWhereOrNull((e) => e.id == selectedSpaceId.value);
      final existingCourses = await db.getCoursesWithSessions();
      final existingTasks = await db.getAllTasks();

      final raw = await geminiService.extractFromImages(
        apiKey: key,
        model: s.geminiModel,
        imageBytesList: bytesList,
        spaceName: sp?.name ?? 'Kuliah',
        existingCourseNames: existingCourses.map((e) => e.course.name).toList(),
      );

      scheduleCandidates.value = DuplicateDetectorUtil.checkScheduleDuplicates(
        raw.schedules,
        existingCourses,
      );
      taskCandidates.value = DuplicateDetectorUtil.checkTaskDuplicates(
        raw.tasks,
        existingTasks,
      );
      warnings.value = raw.warnings;
      return true;
    } catch (e) {
      errorMessage.value = e.toString();
      return false;
    } finally {
      isAnalyzing.value = false;
    }
  }

  void toggleSchedule(String id) {
    scheduleCandidates.value = scheduleCandidates
        .map((s) => s.id == id ? s.copyWith(isSelected: !s.isSelected) : s)
        .toList();
  }

  void toggleTask(String id) {
    taskCandidates.value = taskCandidates
        .map((t) => t.id == id ? t.copyWith(isSelected: !t.isSelected) : t)
        .toList();
  }

  Future<int> saveSelected() async {
    final activeSem = await db.getActiveSemester();
    var count = 0;
    const palette = ['sky', 'mint', 'butter', 'lilac', 'pink'];

    final grouped = <String, List<ScanScheduleCandidate>>{};
    for (final s in scheduleCandidates.where((s) => s.isSelected)) {
      grouped.putIfAbsent(s.courseName.trim().toLowerCase(), () => []).add(s);
    }

    var idx = 0;
    for (final entry in grouped.entries) {
      final first = entry.value.first;
      await db.saveCourseWithSessions(
        Course(
          spaceId: selectedSpaceId.value,
          semesterId: activeSem?.id,
          name: first.courseName,
          code: first.courseCode,
          room: first.room,
          lecturer: first.lecturer,
          sks: first.sks,
          colorKey: palette[idx % palette.length],
        ),
        entry.value
            .map(
              (s) => ClassSession(
                courseId: 0,
                dayOfWeek: s.dayOfWeek,
                startTime: s.startTime,
                endTime: s.endTime,
                room: s.room,
              ),
            )
            .toList(),
      );
      idx++;
      count++;
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    for (final t in taskCandidates.where((t) => t.isSelected)) {
      int? deadlineMs;
      if (t.deadlineDateIso != null) {
        final d = DateTime.tryParse(t.deadlineDateIso!);
        if (d != null) {
          var hh = 23;
          var mm = 59;
          if (t.deadlineTime != null && t.deadlineTime!.contains(':')) {
            final parts = t.deadlineTime!.split(':');
            hh = int.tryParse(parts[0]) ?? 23;
            mm = int.tryParse(parts[1]) ?? 59;
          }
          deadlineMs = DateTime(d.year, d.month, d.day, hh, mm).millisecondsSinceEpoch;
        }
      }
      await db.saveTaskWithSubTasks(
        TaskItem(
          spaceId: selectedSpaceId.value,
          title: t.title,
          notes: t.description,
          deadlineMs: deadlineMs,
          hasTime: t.deadlineTime != null,
          priority: t.priority,
          source: TaskSource.aiScan,
          createdAtMs: now,
        ),
        const [],
      );
      count++;
    }

    await mainController.refreshAllData();
    return count;
  }
}
