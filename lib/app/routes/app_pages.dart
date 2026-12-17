import 'package:get/get.dart';
import '../views/campus/campus_sync_view.dart';
import '../views/main_shell_view.dart';
import '../views/onboarding/onboarding_view.dart';
import '../views/scan/scan_review_view.dart';
import '../views/scan/scan_view.dart';
import '../views/settings/settings_view.dart';
import '../views/spaces/space_detail_view.dart';
import 'app_routes.dart';

class AppPages {
  AppPages._();

  static final routes = <GetPage<dynamic>>[
    GetPage(name: AppRoutes.onboarding, page: () => const OnboardingView()),
    GetPage(name: AppRoutes.home, page: () => const MainShellView()),
    GetPage(name: AppRoutes.campusSync, page: () => const CampusSyncView()),
    GetPage(name: AppRoutes.scan, page: () => const ScanView()),
    GetPage(name: AppRoutes.scanReview, page: () => const ScanReviewView()),
    GetPage(name: AppRoutes.spaceDetail, page: () => const SpaceDetailView()),
    GetPage(name: AppRoutes.settings, page: () => const SettingsView()),
  ];
}
