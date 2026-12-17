import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app/bindings/app_binding.dart';
import 'app/controllers/main_controller.dart';
import 'app/core/theme/app_colors.dart';
import 'app/core/theme/app_theme.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  AppBinding().dependencies();
  runApp(const SchedulyApp());
}

class SchedulyApp extends StatelessWidget {
  const SchedulyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final mainCtrl = Get.find<MainController>();
    return Obx(() {
      if (!mainCtrl.isReady.value) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          home: const Scaffold(
            backgroundColor: AppColors.paperCream,
            body: Center(
              child: CircularProgressIndicator(color: AppColors.slateBlueDeep),
            ),
          ),
        );
      }

      final initial = mainCtrl.settings.value.onboardingDone
          ? AppRoutes.home
          : AppRoutes.onboarding;

      return GetMaterialApp(
        title: 'Scheduly',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        initialRoute: initial,
        getPages: AppPages.routes,
      );
    });
  }
}
