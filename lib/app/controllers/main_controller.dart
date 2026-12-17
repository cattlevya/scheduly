import 'package:get/get.dart';
import '../models/user_settings.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';
import '../services/settings_service.dart';
import 'home_controller.dart';
import 'schedule_controller.dart';
import 'spaces_controller.dart';
import 'task_controller.dart';

class MainController extends GetxController {
  final DatabaseService db;
  final SettingsService settingsService;
  final NotificationService notifications;

  MainController({
    required this.db,
    required this.settingsService,
    required this.notifications,
  });

  final tabIndex = 0.obs;
  final settings = const UserSettings().obs;
  final isReady = false.obs;

  @override
  void onInit() {
    super.onInit();
    reloadSettings();
  }

  Future<void> reloadSettings() async {
    settings.value = await settingsService.load();
    isReady.value = true;
  }

  Future<void> refreshAllData() async {
    await reloadSettings();
    if (Get.isRegistered<HomeController>()) {
      await Get.find<HomeController>().loadData();
    }
    if (Get.isRegistered<ScheduleController>()) {
      await Get.find<ScheduleController>().loadData();
    }
    if (Get.isRegistered<TaskController>()) {
      await Get.find<TaskController>().loadData();
    }
    if (Get.isRegistered<SpacesController>()) {
      await Get.find<SpacesController>().loadSpaces();
    }
    final s = settings.value;
    final tasks = await db.getAllTasks();
    final courses = await db.getCoursesWithSessions();
    await notifications.rescheduleAll(
      enabled: s.notificationsEnabled,
      offsetMinutes: s.defaultReminderMinutes,
      tasks: tasks,
      courses: courses,
    );
  }
}
