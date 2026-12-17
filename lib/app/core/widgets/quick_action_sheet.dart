import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'calendar_buddy_mascot.dart';

class QuickActionSheet extends StatelessWidget {
  final VoidCallback onSyncCampus;
  final VoidCallback onScanSchedule;
  final VoidCallback onAddTask;
  final VoidCallback onAddCourse;
  final VoidCallback onAddSpace;

  const QuickActionSheet({
    super.key,
    required this.onSyncCampus,
    required this.onScanSchedule,
    required this.onAddTask,
    required this.onAddCourse,
    required this.onAddSpace,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: const BoxDecoration(
        color: AppColors.paperCream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderWarm,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tambah ke Scheduly',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.inkCharcoal,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Pilih cara cepat mengisi agenda kuliah dan tugas',
                        style: TextStyle(fontSize: 13, color: AppColors.inkSecondary),
                      ),
                    ],
                  ),
                ),
                CalendarBuddyMascot(mood: MascotMood.wink, size: 46),
              ],
            ),
            const SizedBox(height: 16),
            _ActionTile(
              icon: Icons.cloud_sync_outlined,
              iconBg: AppColors.skyWash,
              title: 'Sinkronkan eLDirU / Teraversa',
              subtitle: 'Tarik jadwal kuliah dan deadline tugas langsung dari portal UNSOED',
              badge: 'Portal Kampus',
              onTap: () {
                Navigator.pop(context);
                onSyncCampus();
              },
            ),
            _ActionTile(
              icon: Icons.photo_camera_outlined,
              iconBg: AppColors.butterWarm,
              title: 'Pindai Screenshot Jadwal',
              subtitle: 'Ekstrak otomatis dari foto KRS, SIAKAD, atau pengumuman WA',
              onTap: () {
                Navigator.pop(context);
                onScanSchedule();
              },
            ),
            _ActionTile(
              icon: Icons.check_circle_outline_rounded,
              iconBg: AppColors.pastelMint,
              title: 'Tugas Baru',
              subtitle: 'Catat deadline kuliah atau kepanitiaan',
              onTap: () {
                Navigator.pop(context);
                onAddTask();
              },
            ),
            _ActionTile(
              icon: Icons.calendar_month_outlined,
              iconBg: AppColors.pastelLilac,
              title: 'Matkul & Sesi Kelas',
              subtitle: 'Tambahkan jadwal mata kuliah mingguan secara manual',
              onTap: () {
                Navigator.pop(context);
                onAddCourse();
              },
            ),
            _ActionTile(
              icon: Icons.folder_outlined,
              iconBg: AppColors.paperMuted,
              title: 'Folder Organisasi / Proker',
              subtitle: 'Buat ruang kerja baru untuk himpunan, kepanitiaan, atau UKM',
              onTap: () {
                Navigator.pop(context);
                onAddSpace();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final String title;
  final String subtitle;
  final String? badge;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    this.badge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceWarm,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.borderWarm, width: 1.1),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppColors.inkCharcoal, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.inkCharcoal,
                          ),
                        ),
                      ),
                      if (badge != null) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.skyWash,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.skyBorder),
                          ),
                          child: Text(
                            badge!,
                            softWrap: false,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.slateBlueDeep,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 12.5, color: AppColors.inkSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
