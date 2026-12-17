import 'package:get/get.dart';
import '../controllers/campus_sync_controller.dart';
import '../controllers/home_controller.dart';
import '../controllers/main_controller.dart';
import '../controllers/onboarding_controller.dart';
import '../controllers/scan_controller.dart';
import '../controllers/schedule_controller.dart';
import '../controllers/settings_controller.dart';
import '../controllers/space_detail_controller.dart';
import '../controllers/spaces_controller.dart';
import '../controllers/task_controller.dart';
import '../services/backup_service.dart';
import '../services/database_service.dart';
import '../services/gemini_scan_service.dart';
import '../services/moodle_eldiru_service.dart';
import '../services/notification_service.dart';
import '../services/settings_service.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    final db = Get.put(DatabaseService(), permanent: true);
    final settingsService = Get.put(SettingsService(), permanent: true);
    final notifications = Get.put(NotificationService(), permanent: true);
    final moodleService = Get.put(MoodleEldiruService(), permanent: true);
    final geminiService = Get.put(GeminiScanService(), permanent: true);
    final backupService = Get.put(BackupService(db), permanent: true);

    final mainController = Get.put(
      MainController(
        db: db,
        settingsService: settingsService,
        notifications: notifications,
      ),
      permanent: true,
    );

    Get.lazyPut(
      () => OnboardingController(
        settingsService: settingsService,
        mainController: mainController,
      ),
      fenix: true,
    );
    Get.lazyPut(
      () => HomeController(db: db, mainController: mainController),
      fenix: true,
    );
    Get.lazyPut(
      () => ScheduleController(db: db, mainController: mainController),
      fenix: true,
    );
    Get.lazyPut(
      () => TaskController(db: db, mainController: mainController),
      fenix: true,
    );
    Get.lazyPut(
      () => SpacesController(db: db, mainController: mainController),
      fenix: true,
    );
    Get.lazyPut(
      () => SpaceDetailController(db: db, mainController: mainController),
      fenix: true,
    );
    Get.lazyPut(
      () => CampusSyncController(
        db: db,
        settingsService: settingsService,
        moodleService: moodleService,
        mainController: mainController,
      ),
      fenix: true,
    );
    Get.lazyPut(
      () => ScanController(
        db: db,
        settingsService: settingsService,
        geminiService: geminiService,
        mainController: mainController,
      ),
      fenix: true,
    );
    Get.lazyPut(
      () => SettingsController(
        db: db,
        settingsService: settingsService,
        backupService: backupService,
        geminiService: geminiService,
        mainController: mainController,
      ),
      fenix: true,
    );
  }
}
