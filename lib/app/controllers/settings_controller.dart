import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../routes/app_routes.dart';
import '../services/backup_service.dart';
import '../services/database_service.dart';
import '../services/gemini_scan_service.dart';
import '../services/settings_service.dart';
import 'main_controller.dart';

class SettingsController extends GetxController {
  final DatabaseService db;
  final SettingsService settingsService;
  final BackupService backupService;
  final GeminiScanService geminiService;
  final MainController mainController;

  SettingsController({
    required this.db,
    required this.settingsService,
    required this.backupService,
    required this.geminiService,
    required this.mainController,
  });

  final apiKeyInput = ''.obs;
  final selectedModel = 'gemini-2.5-flash'.obs;
  final statusMessage = RxnString();
  final isTestingGemini = false.obs;

  @override
  void onInit() {
    super.onInit();
    syncInputs();
  }

  Future<void> syncInputs() async {
    final s = await settingsService.load();
    apiKeyInput.value = s.geminiApiKey ?? '';
    selectedModel.value = s.geminiModel;
  }

  Future<void> saveProfile({
    required String name,
    required String nim,
    required String major,
    required String semester,
    required String university,
  }) async {
    final cur = mainController.settings.value;
    await settingsService.saveProfile(
      name: name.trim().isEmpty ? cur.userName : name.trim(),
      nim: nim.trim().isEmpty ? cur.userNim : nim.trim(),
      major: major.trim().isEmpty ? cur.userMajor : major.trim(),
      semester: semester.trim().isEmpty ? cur.userSemester : semester.trim(),
      university: university.trim().isEmpty ? cur.userUniversity : university.trim(),
      cardColorKey: cur.cardColorKey,
    );
    await mainController.reloadSettings();
    statusMessage.value = 'Profil KTM diperbarui.';
  }

  Future<void> saveGeminiKey() async {
    await settingsService.saveGeminiApiKey(apiKeyInput.value);
    await mainController.reloadSettings();
    statusMessage.value = 'API key Gemini disimpan aman.';
  }

  Future<void> selectModel(String model) async {
    selectedModel.value = model;
    await settingsService.setGeminiModel(model);
    await mainController.reloadSettings();
  }

  Future<void> testGeminiConnection() async {
    isTestingGemini.value = true;
    try {
      final res = await geminiService.testConnection(
        apiKey: apiKeyInput.value,
        model: selectedModel.value,
      );
      statusMessage.value = res.$2;
    } finally {
      isTestingGemini.value = false;
    }
  }

  Future<void> toggleNotifications(bool enabled) async {
    await settingsService.setNotifications(enabled: enabled);
    await mainController.refreshAllData();
  }

  Future<void> setReminderMinutes(int minutes) async {
    await settingsService.setNotifications(defaultMinutes: minutes);
    await mainController.refreshAllData();
  }

  Future<void> exportBackup() async {
    final json = await backupService.exportToJson();
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/scheduly_backup.json');
    await file.writeAsString(json);
    await Share.shareXFiles([XFile(file.path)], text: 'Cadangan data Scheduly');
  }

  Future<void> importBackup() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (picked == null || picked.files.single.path == null) return;
    final raw = await File(picked.files.single.path!).readAsString();
    await backupService.importFromJson(raw);
    await mainController.refreshAllData();
    statusMessage.value = 'Cadangan JSON berhasil dipulihkan.';
  }

  Future<void> clearAllData() async {
    await db.clearAllDataAndReseed();
    await mainController.refreshAllData();
    statusMessage.value = 'Semua data lokal berhasil dihapus.';
  }

  Future<void> reopenOnboarding() async {
    await settingsService.setOnboardingDone(false);
    await mainController.reloadSettings();
    Get.offAllNamed(AppRoutes.onboarding);
  }
}
