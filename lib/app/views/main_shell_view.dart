import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/main_controller.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/quick_action_sheet.dart';
import '../core/widgets/scheduly_chrome.dart';
import '../models/campus_sync_models.dart';
import '../routes/app_routes.dart';
import 'home/home_view.dart';
import 'schedule/add_course_sheet.dart';
import 'schedule/schedule_view.dart';
import 'spaces/spaces_view.dart';
import 'tasks/add_edit_task_sheet.dart';
import 'tasks/add_space_sheet.dart';
import 'tasks/tasks_view.dart';

class MainShellView extends GetView<MainController> {
  const MainShellView({super.key});

  @override
  Widget build(BuildContext context) {
    const pages = [
      HomeView(),
      ScheduleView(),
      TasksView(),
      SpacesView(),
    ];

    return Obx(() {
      final idx = controller.tabIndex.value;
      return Scaffold(
        backgroundColor: AppColors.paperCream,
        body: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              Column(
                children: [
                  const SchedulyBrandBar(),
                  Expanded(
                    child: IndexedStack(index: idx, children: pages),
                  ),
                ],
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: FloatingCapsuleDock(
                  currentIndex: idx,
                  onSelectTab: (v) => controller.tabIndex.value = v,
                  onTapAdd: () => _openQuickActions(context),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  void _openQuickActions(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => QuickActionSheet(
        onSyncCampus: () =>
            Get.toNamed(AppRoutes.campusSync, arguments: CampusPortal.eldiru),
        onScanSchedule: () => Get.toNamed(AppRoutes.scan),
        onAddTask: () {
          controller.tabIndex.value = 2;
          showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => const AddEditTaskSheet(),
          );
        },
        onAddCourse: () {
          controller.tabIndex.value = 1;
          showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => const AddCourseSheet(),
          );
        },
        onAddSpace: () {
          controller.tabIndex.value = 3;
          showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => const AddSpaceSheet(),
          );
        },
      ),
    );
  }
}
