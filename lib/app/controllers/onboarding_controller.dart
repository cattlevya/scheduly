import 'package:get/get.dart';
import '../routes/app_routes.dart';
import '../services/settings_service.dart';
import 'main_controller.dart';

class OnboardingController extends GetxController {
  final SettingsService settingsService;
  final MainController mainController;

  OnboardingController({
    required this.settingsService,
    required this.mainController,
  });

  final step = 0.obs;
  final name = 'Dimas Pratama'.obs;
  final nim = '2310101049'.obs;
  final major = 'Informatika'.obs;
  final semester = '5'.obs;
  final university = 'Universitas Jenderal Soedirman'.obs;
  final cardColorKey = 'sky'.obs;
  final teraversaConnected = false.obs;
  final eldiruConnected = false.obs;

  @override
  void onInit() {
    super.onInit();
    syncFromSettings();
  }

  Future<void> syncFromSettings() async {
    final s = await settingsService.load();
    name.value = s.userName;
    nim.value = s.userNim;
    major.value = s.userMajor;
    semester.value = s.userSemester;
    university.value = s.userUniversity;
    cardColorKey.value = s.cardColorKey;
    teraversaConnected.value = s.teraversaConnected;
    eldiruConnected.value = s.eldiruConnected;
  }

  Future<void> finishOnboarding() async {
    await settingsService.saveProfile(
      name: name.value.trim().isEmpty ? 'Mahasiswa Unsoed' : name.value.trim(),
      nim: nim.value.trim().isEmpty ? '-' : nim.value.trim(),
      major: major.value.trim().isEmpty ? 'Informatika' : major.value.trim(),
      semester: semester.value.trim().isEmpty ? '1' : semester.value.trim(),
      university: university.value.trim().isEmpty
          ? 'Universitas Jenderal Soedirman'
          : university.value.trim(),
      cardColorKey: cardColorKey.value,
    );
    await settingsService.setOnboardingDone(true);
    await mainController.refreshAllData();
    Get.offAllNamed(AppRoutes.home);
  }

  Future<void> skipOnboarding() async {
    await settingsService.setOnboardingDone(true);
    await mainController.refreshAllData();
    Get.offAllNamed(AppRoutes.home);
  }
}
