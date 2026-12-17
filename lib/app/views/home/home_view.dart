import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/home_controller.dart';
import '../../controllers/main_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/id_card.dart';
import '../../core/widgets/next_class_card.dart';
import '../../core/widgets/todo_task_card.dart';
import '../../models/campus_sync_models.dart';
import '../../routes/app_routes.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final mainCtrl = Get.find<MainController>();

    return Obx(() {
      final s = mainCtrl.settings.value;
      final firstName = s.userName.trim().split(' ').first;
      final selDate = controller.selectedDate.value;
      final sessions = controller.daySessions;
      final idx = controller.currentSessionIndex.value;
      final activeSession = sessions.isNotEmpty && idx < sessions.length ? sessions[idx] : null;

      return ListView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 110),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _formatIndonesianDate(selDate),
                      style: const TextStyle(fontSize: 13, color: AppColors.inkSecondary),
                    ),
                    Text(
                      'Halo, $firstName',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppColors.inkCharcoal,
                      ),
                    ),
                  ],
                ),
              ),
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
                  '${controller.todayProgressPercent.value}%',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.inkCharcoal,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: () => Get.toNamed(AppRoutes.settings),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWarm,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.borderWarm),
                  ),
                  child: const Icon(Icons.settings_outlined, color: AppColors.inkCharcoal),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _WeekStrip(
            selectedDate: selDate,
            onSelect: controller.selectDate,
          ),
          const SizedBox(height: 14),
          IdCard(
            name: s.userName,
            initials: s.initials,
            major: s.userMajor,
            semesterLabel: controller.activeSemesterLabel.value,
            university: s.userUniversity,
            nim: s.userNim,
            cardColorKey: s.cardColorKey,
          ),
          const SizedBox(height: 14),
          NextClassCard(
            session: activeSession,
            badgeLabel: activeSession == null
                ? 'Kosong'
                : (sessions.length > 1 ? '${idx + 1}/${sessions.length} Sesi' : 'Hari Ini'),
            statusLabel: activeSession == null ? 'Siap diisi' : 'Kelas berikutnya',
            canPrev: idx > 0,
            canNext: idx < sessions.length - 1,
            onPrev: controller.prevSession,
            onNext: controller.nextSession,
            onTapCard: () => mainCtrl.tabIndex.value = 1,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _ShortcutButton(
                  icon: Icons.cloud_sync_outlined,
                  iconBg: AppColors.skyWash,
                  label: 'Sync eLDirU',
                  onTap: () => Get.toNamed(AppRoutes.campusSync, arguments: CampusPortal.eldiru),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ShortcutButton(
                  icon: Icons.photo_camera_outlined,
                  iconBg: AppColors.butterWarm,
                  label: 'Pindai Jadwal',
                  onTap: () => Get.toNamed(AppRoutes.scan),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tugas Aktif',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              GestureDetector(
                onTap: () => mainCtrl.tabIndex.value = 2,
                child: const Text(
                  'Lihat semua',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slateBlueDeep,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (controller.activeTasks.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surfaceWarm,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.borderWarm),
              ),
              child: const Column(
                children: [
                  Text(
                    'Belum ada tugas aktif',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Tarik tugas dari eLDirU atau ketuk + di bawah untuk menambah.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: AppColors.inkSecondary),
                  ),
                ],
              ),
            )
          else
            for (final item in controller.activeTasks)
              TodoTaskCard(
                item: item,
                onToggleDone: () => controller.toggleTaskDone(item),
                onTap: () => mainCtrl.tabIndex.value = 2,
              ),
        ],
      );
    });
  }

  String _formatIndonesianDate(DateTime d) {
    const days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return '${days[d.weekday - 1]}, ${d.day} ${months[d.month - 1]}';
  }
}

class _WeekStrip extends StatelessWidget {
  final DateTime selectedDate;
  final ValueChanged<DateTime> onSelect;

  const _WeekStrip({required this.selectedDate, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    const labels = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    final monday = selectedDate.subtract(Duration(days: selectedDate.weekday - 1));

    return Row(
      children: List.generate(7, (i) {
        final day = monday.add(Duration(days: i));
        final selected = day.year == selectedDate.year &&
            day.month == selectedDate.month &&
            day.day == selectedDate.day;
        return Expanded(
          child: GestureDetector(
            onTap: () => onSelect(day),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: selected ? AppColors.paperMuted : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
                border: selected ? Border.all(color: AppColors.borderWarm) : null,
              ),
              child: Column(
                children: [
                  Text(
                    '${day.day}',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    labels[i],
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? AppColors.slateBlueDeep : AppColors.inkSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _ShortcutButton extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final String label;
  final VoidCallback onTap;

  const _ShortcutButton({
    required this.icon,
    required this.iconBg,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceWarm,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderWarm),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: AppColors.inkCharcoal),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
