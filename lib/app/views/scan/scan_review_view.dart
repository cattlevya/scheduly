import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/scan_controller.dart';
import '../../core/theme/app_colors.dart';

class ScanReviewView extends GetView<ScanController> {
  const ScanReviewView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Scaffold(
        backgroundColor: AppColors.paperCream,
        appBar: AppBar(title: const Text('Tinjau Hasil Pindai')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (controller.warnings.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.butterWarm,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(controller.warnings.join('\n')),
              ),
            if (controller.scheduleCandidates.isNotEmpty) ...[
              const Text('Kandidat Jadwal', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              for (final s in controller.scheduleCandidates)
                Card(
                  child: CheckboxListTile(
                    value: s.isSelected,
                    onChanged: (_) => controller.toggleSchedule(s.id),
                    title: Text(s.courseName, style: const TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text(
                      s.duplicateWarning ??
                          'Hari ${s.dayOfWeek} · ${s.startTime}-${s.endTime} · ${s.room ?? '-'}',
                    ),
                  ),
                ),
            ],
            if (controller.taskCandidates.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text('Kandidat Tugas', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              for (final t in controller.taskCandidates)
                Card(
                  child: CheckboxListTile(
                    value: t.isSelected,
                    onChanged: (_) => controller.toggleTask(t.id),
                    title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text(t.duplicateWarning ?? t.deadlineDateIso ?? 'Tanpa deadline'),
                  ),
                ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: () async {
                  await controller.saveSelected();
                  Get.close(2);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.dockDark,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Simpan ke Scheduly', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
          ],
        ),
      );
    });
  }
}
