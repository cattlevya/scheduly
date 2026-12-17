import 'package:get/get.dart';
import '../core/utils/deadline_group_util.dart';
import '../models/entities.dart';
import '../models/enums.dart';
import '../services/database_service.dart';
import 'main_controller.dart';

class TaskController extends GetxController {
  final DatabaseService db;
  final MainController mainController;

  TaskController({required this.db, required this.mainController});

  final spaces = <Space>[].obs;
  final selectedSpaceId = RxnInt();
  final searchQuery = ''.obs;
  final groupedTasks = <DeadlineGroup, List<TaskUiModel>>{}.obs;
  final completedCount = 0.obs;
  final totalCount = 0.obs;
  final progressPercent = 0.obs;
  final lastCompletedTask = Rxn<TaskItem>();
  final isSaving = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  void setFilterSpace(int? spaceId) {
    selectedSpaceId.value = spaceId;
    loadData();
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
    loadData();
  }

  Future<void> loadData() async {
    final allSpaces = await db.getAllSpaces();
    spaces.value = allSpaces;
    final spaceMap = {for (final s in allSpaces) s.id: s};

    final allTasks = await db.getAllTasks(spaceId: selectedSpaceId.value);
    final q = searchQuery.value.trim().toLowerCase();
    final filtered = q.isEmpty
        ? allTasks
        : allTasks.where((t) => t.title.toLowerCase().contains(q)).toList();

    final map = <DeadlineGroup, List<TaskUiModel>>{};
    int done = 0;
    final now = DateTime.now();

    for (final t in filtered) {
      if (t.status == TaskStatus.done) {
        done++;
        continue;
      }
      final sp = spaceMap[t.spaceId];
      final subs = await db.getSubTasks(t.id);
      final grp = DeadlineGroupUtil.classify(
        deadlineMs: t.deadlineMs,
        hasTime: t.hasTime,
        now: now,
      );
      map.putIfAbsent(grp, () => []).add(
            TaskUiModel(
              task: t,
              spaceName: sp?.name ?? 'Pribadi',
              spaceColorKey: sp?.colorKey ?? 'sky',
              subTasks: subs,
              group: grp,
            ),
          );
    }

    groupedTasks.value = map;
    completedCount.value = done;
    totalCount.value = filtered.length;
    progressPercent.value =
        filtered.isEmpty ? 0 : ((done * 100) / filtered.length).round();
  }

  Future<void> toggleDone(TaskItem task) async {
    final isNowDone = task.status != TaskStatus.done;
    await db.updateTaskStatus(task.id, isNowDone ? TaskStatus.done : TaskStatus.todo);
    if (isNowDone) {
      lastCompletedTask.value = task;
    } else {
      lastCompletedTask.value = null;
    }
    await mainController.refreshAllData();
  }

  Future<void> undoLastDone() async {
    final prev = lastCompletedTask.value;
    if (prev == null) return;
    lastCompletedTask.value = null;
    await db.updateTaskStatus(prev.id, TaskStatus.todo);
    await mainController.refreshAllData();
  }

  Future<String?> saveTask({
    TaskItem? existing,
    required String title,
    String? notes,
    int? spaceId,
    int? prokerId,
    int? deadlineMs,
    bool hasTime = false,
    TaskPriority priority = TaskPriority.medium,
    List<SubTask> subTasks = const [],
  }) async {
    if (title.trim().isEmpty) return 'Judul tugas wajib diisi.';
    if (isSaving.value) return null;
    isSaving.value = true;
    try {
      final now = DateTime.now().millisecondsSinceEpoch;
      final item = TaskItem(
        id: existing?.id ?? 0,
        spaceId: spaceId ?? existing?.spaceId ?? (selectedSpaceId.value ?? 1),
        courseId: existing?.courseId,
        prokerId: prokerId ?? existing?.prokerId,
        title: title.trim(),
        notes: notes?.trim().isEmpty ?? true ? null : notes!.trim(),
        deadlineMs: deadlineMs,
        hasTime: hasTime,
        priority: priority,
        status: existing?.status ?? TaskStatus.todo,
        source: existing?.source ?? TaskSource.manual,
        assigneeLabel: existing?.assigneeLabel,
        createdAtMs: existing?.createdAtMs ?? now,
        completedAtMs: existing?.completedAtMs,
      );
      await db.saveTaskWithSubTasks(item, subTasks);
      await mainController.refreshAllData();
      return null;
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> deleteTask(int taskId) async {
    await db.deleteTask(taskId);
    await mainController.refreshAllData();
  }
}
