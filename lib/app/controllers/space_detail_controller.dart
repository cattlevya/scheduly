import 'package:get/get.dart';
import '../models/entities.dart';
import '../models/enums.dart';
import '../services/database_service.dart';
import 'main_controller.dart';

class SpaceDetailController extends GetxController {
  final DatabaseService db;
  final MainController mainController;

  SpaceDetailController({required this.db, required this.mainController});

  final space = Rxn<Space>();
  final divisions = <Division>[].obs;
  final prokers = <Proker>[].obs;
  final tasks = <TaskItem>[].obs;
  final events = <EventItem>[].obs;
  final childSpaces = <Space>[].obs;

  final activeTab = 0.obs;
  final prokerStatusFilter = Rxn<ProkerStatus>();

  int _spaceId = 1;

  void initSpace(int spaceId) {
    _spaceId = spaceId;
    loadDetail();
  }

  Future<void> loadDetail() async {
    final all = await db.getAllSpaces(includeArchived: true);
    space.value = all.firstWhereOrNull((s) => s.id == _spaceId);
    childSpaces.value = all.where((s) => s.parentId == _spaceId).toList();
    divisions.value = await db.getDivisions(_spaceId);
    prokers.value = await db.getProkers(_spaceId);
    tasks.value = await db.getAllTasks(spaceId: _spaceId);
    events.value = await db.getAllEvents(spaceId: _spaceId);
  }

  Future<String?> addDivision(String name) async {
    if (name.trim().isEmpty) return 'Nama divisi tidak boleh kosong.';
    const colors = ['sky', 'mint', 'butter', 'lilac', 'pink'];
    await db.insertDivision(
      Division(
        spaceId: _spaceId,
        name: name.trim(),
        colorKey: colors[divisions.length % colors.length],
      ),
    );
    await loadDetail();
    return null;
  }

  Future<String?> saveProker({
    int id = 0,
    required String name,
    int? divisionId,
    String? description,
    ProkerStatus status = ProkerStatus.rencana,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    if (name.trim().isEmpty) return 'Nama proker wajib diisi.';
    if (startDate != null && endDate != null && endDate.isBefore(startDate)) {
      return 'Tanggal selesai harus sama atau setelah tanggal mulai.';
    }
    await db.saveProker(
      Proker(
        id: id,
        spaceId: _spaceId,
        divisionId: divisionId,
        name: name.trim(),
        description: description?.trim().isEmpty ?? true ? null : description!.trim(),
        startDateIso: startDate != null ? _iso(startDate) : null,
        endDateIso: endDate != null ? _iso(endDate) : null,
        status: status,
      ),
    );
    await loadDetail();
    return null;
  }

  Future<String?> saveEvent({
    required String title,
    required DateTime date,
    required String startTime,
    required String endTime,
    String? location,
    EventType type = EventType.rapat,
    int? prokerId,
    bool repeatWeekly = false,
  }) async {
    if (title.trim().isEmpty) return 'Judul kegiatan wajib diisi.';
    final sParts = startTime.split(':');
    final eParts = endTime.split(':');
    final startDt = DateTime(
      date.year,
      date.month,
      date.day,
      int.tryParse(sParts[0]) ?? 9,
      int.tryParse(sParts[1]) ?? 0,
    );
    final endDt = DateTime(
      date.year,
      date.month,
      date.day,
      int.tryParse(eParts[0]) ?? 11,
      int.tryParse(eParts[1]) ?? 0,
    );
    if (!endDt.isAfter(startDt)) {
      return 'Jam selesai harus lebih akhir daripada jam mulai.';
    }
    await db.saveEvent(
      EventItem(
        spaceId: _spaceId,
        prokerId: prokerId,
        title: title.trim(),
        startMs: startDt.millisecondsSinceEpoch,
        endMs: endDt.millisecondsSinceEpoch,
        location: location?.trim().isEmpty ?? true ? null : location!.trim(),
        type: type,
        repeatWeekly: repeatWeekly,
      ),
    );
    await loadDetail();
    return null;
  }

  Future<String?> addSpaceTask({
    required String title,
    String? notes,
    int? prokerId,
    TaskPriority priority = TaskPriority.medium,
  }) async {
    if (title.trim().isEmpty) return 'Judul tugas wajib diisi.';
    await db.saveTaskWithSubTasks(
      TaskItem(
        spaceId: _spaceId,
        prokerId: prokerId,
        title: title.trim(),
        notes: notes?.trim().isEmpty ?? true ? null : notes!.trim(),
        priority: priority,
        createdAtMs: DateTime.now().millisecondsSinceEpoch,
      ),
      const [],
    );
    await mainController.refreshAllData();
    await loadDetail();
    return null;
  }

  Future<void> toggleTask(TaskItem t) async {
    final next = t.status == TaskStatus.done ? TaskStatus.todo : TaskStatus.done;
    await db.updateTaskStatus(t.id, next);
    await mainController.refreshAllData();
    await loadDetail();
  }

  String _iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
