import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/task_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/calendar_buddy_mascot.dart';
import '../../core/widgets/todo_task_card.dart';
import '../../models/campus_sync_models.dart';
import '../../models/enums.dart';
import '../../routes/app_routes.dart';
import 'add_edit_task_sheet.dart';
import 'add_space_sheet.dart';

class TasksView extends GetView<TaskController> {
  const TasksView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final groups = controller.groupedTasks;
      final hasOverdue = (groups[DeadlineGroup.overdue]?.isNotEmpty ?? false);

      return Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 120),
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Tugas',
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
                    ),
                  ),
                  CalendarBuddyMascot(
                    mood: hasOverdue ? MascotMood.sad : MascotMood.happy,
                    size: 46,
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.skyWash,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.skyPowder, width: 2),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${controller.progressPercent.value}%',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => Get.toNamed(
                      AppRoutes.campusSync,
                      arguments: CampusPortal.eldiru,
                    ),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.paperMuted,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.borderWarm),
                      ),
                      child: const Icon(Icons.cloud_sync_outlined, color: AppColors.inkCharcoal),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => const AddEditTaskSheet(),
                    ),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: AppColors.slateBlueDeep,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.add_rounded, color: Colors.white),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                onChanged: controller.setSearchQuery,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search_rounded),
                  hintText: 'Cari tugas...',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.borderWarm),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterChipBtn(
                      label: 'Semua',
                      selected: controller.selectedSpaceId.value == null,
                      onTap: () => controller.setFilterSpace(null),
                    ),
                    for (final sp in controller.spaces)
                      _FilterChipBtn(
                        label: sp.name,
                        selected: controller.selectedSpaceId.value == sp.id,
                        onTap: () => controller.setFilterSpace(sp.id),
                      ),
                    GestureDetector(
                      onTap: () => showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => const AddSpaceSheet(),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.borderWarm),
                        ),
                        child: const Text(
                          '+ Folder',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (groups.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  child: Column(
                    children: [
                      const Text(
                        'Belum ada tugas',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Tambah tugas pertamamu sekarang.',
                        style: TextStyle(fontSize: 13, color: AppColors.inkSecondary),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () => showModalBottomSheet<void>(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (_) => const AddEditTaskSheet(),
                        ),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Tambah Tugas'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.slateBlueDeep,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                for (final entry in [
                  (DeadlineGroup.overdue, 'Terlambat'),
                  (DeadlineGroup.today, 'Hari Ini'),
                  (DeadlineGroup.thisWeek, 'Minggu Ini'),
                  (DeadlineGroup.later, 'Mendatang'),
                  (DeadlineGroup.noDeadline, 'Tanpa Deadline'),
                ])
                  if ((groups[entry.$1] ?? const []).isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8, top: 4),
                      child: Text(
                        '${entry.$2} (${groups[entry.$1]!.length})',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: entry.$1 == DeadlineGroup.overdue
                              ? AppColors.alertRed
                              : AppColors.inkSecondary,
                        ),
                      ),
                    ),
                    for (final item in groups[entry.$1]!)
                      TodoTaskCard(
                        item: item,
                        onToggleDone: () => controller.toggleDone(item.task),
                        onTap: () => showModalBottomSheet<void>(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (_) => AddEditTaskSheet(existing: item.task),
                        ),
                      ),
                  ],
              ],
            ],
          ),
          if (controller.lastCompletedTask.value != null)
            Positioned(
              left: 18,
              right: 18,
              bottom: 96,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.dockDark,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Tugas selesai',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                    GestureDetector(
                      onTap: controller.undoLastDone,
                      child: const Text(
                        'Urungkan',
                        style: TextStyle(
                          color: AppColors.skyPowder,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
    });
  }
}

class _FilterChipBtn extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipBtn({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.dockDark : AppColors.paperMuted,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.dockDark : AppColors.borderWarm,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.inkCharcoal,
          ),
        ),
      ),
    );
  }
}
