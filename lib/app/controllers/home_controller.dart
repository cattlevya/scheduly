import 'package:get/get.dart';
import '../core/utils/deadline_group_util.dart';
import '../core/utils/schedule_conflict_util.dart';
import '../models/entities.dart';
import '../models/enums.dart';
import '../services/database_service.dart';
import 'main_controller.dart';

class HomeController extends GetxController {
  final DatabaseService db;
  final MainController mainController;

  HomeController({required this.db, required this.mainController});

  final selectedDate = DateTime.now().obs;
  final activeSemesterLabel = '2026/27'.obs;
  final daySessions = <ClassSessionUiModel>[].obs;
  final currentSessionIndex = 0.obs;
  final activeTasks = <TaskUiModel>[].obs;
  final todayProgressPercent = 0.obs;

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  void selectDate(DateTime date) {
    selectedDate.value = DateTime(date.year, date.month, date.day);
    currentSessionIndex.value = 0;
    loadData();
  }

  void prevSession() {
    if (currentSessionIndex.value > 0) {
      currentSessionIndex.value--;
    }
  }

  void nextSession() {
    if (currentSessionIndex.value < daySessions.length - 1) {
      currentSessionIndex.value++;
    }
  }

  Future<void> loadData() async {
    final activeSem = await db.getActiveSemester();
    activeSemesterLabel.value = activeSem?.name ?? mainController.settings.value.userSemester;

    final courses = await db.getCoursesWithSessions(semesterId: activeSem?.id);
    final day = selectedDate.value.weekday;
    final flat = <ClassSessionUiModel>[];
    for (final c in courses) {
      for (final s in c.sessions) {
        if (s.dayOfWeek == day) {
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
    }
    daySessions.value = ScheduleConflictUtil.calculateConflicts(flat);
    if (currentSessionIndex.value >= daySessions.length) {
      currentSessionIndex.value = 0;
    }

    final spaces = await db.getAllSpaces();
    final spaceMap = {for (final sp in spaces) sp.id: sp};
    final allTasks = await db.getAllTasks();

    final todoTasks = <TaskUiModel>[];
    int todayTotal = 0;
    int todayDone = 0;
    final now = DateTime.now();

    for (final t in allTasks) {
      final grp = DeadlineGroupUtil.classify(
        deadlineMs: t.deadlineMs,
        hasTime: t.hasTime,
        now: now,
      );
      if (grp == DeadlineGroup.today || t.status == TaskStatus.done) {
        if (grp == DeadlineGroup.today) {
          todayTotal++;
          if (t.status == TaskStatus.done) todayDone++;
        }
      }
      if (t.status != TaskStatus.done) {
        final sp = spaceMap[t.spaceId];
        final subs = await db.getSubTasks(t.id);
        todoTasks.add(
          TaskUiModel(
            task: t,
            spaceName: sp?.name ?? 'Pribadi',
            spaceColorKey: sp?.colorKey ?? 'sky',
            subTasks: subs,
            group: grp,
          ),
        );
      }
    }

    activeTasks.value = todoTasks.take(5).toList();
    todayProgressPercent.value =
        todayTotal == 0 ? 0 : ((todayDone * 100) / todayTotal).round();
  }

  Future<void> toggleTaskDone(TaskUiModel item) async {
    final next = item.task.status == TaskStatus.done ? TaskStatus.todo : TaskStatus.done;
    await db.updateTaskStatus(item.task.id, next);
    await mainController.refreshAllData();
  }
}
