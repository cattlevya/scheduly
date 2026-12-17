import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/scan_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/calendar_buddy_mascot.dart';
import '../../core/widgets/scheduly_chrome.dart';
import '../../routes/app_routes.dart';

class ScanView extends GetView<ScanController> {
  const ScanView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Scaffold(
        backgroundColor: AppColors.paperCream,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Get.back<void>(),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.borderWarm),
                        ),
                        child: const Icon(Icons.arrow_back_rounded),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Pindai Screenshot',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                      ),
                    ),
                    CalendarBuddyMascot(
                      mood: controller.isAnalyzing.value ? MascotMood.wink : MascotMood.neutral,
                      size: 42,
                    ),
                  ],
                ),
              ),
              const WavyDivider(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(18),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceWarm,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.borderWarm),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Simpan ke Folder',
                            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final sp in controller.spaces)
                                ChoiceChip(
                                  label: Text(sp.name),
                                  selected: controller.selectedSpaceId.value == sp.id,
                                  onSelected: (_) => controller.selectedSpaceId.value = sp.id,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    GestureDetector(
                      onTap: controller.pickImages,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 18),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceWarm,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.skyBorder, width: 1.4),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: const BoxDecoration(
                                color: AppColors.skyWash,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.add_photo_alternate_outlined,
                                color: AppColors.slateBlueDeep,
                                size: 28,
                              ),
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              'Pilih Screenshot Jadwal atau Tugas',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Ketuk untuk memilih hingga 5 gambar dari galeri.',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 13, color: AppColors.inkSecondary),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (controller.pickedFiles.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 92,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: controller.pickedFiles.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (_, i) => ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(
                              File(controller.pickedFiles[i].path),
                              width: 92,
                              height: 92,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          onPressed: controller.isAnalyzing.value
                              ? null
                              : () async {
                                  final ok = await controller.analyzeImages();
                                  if (ok) Get.toNamed(AppRoutes.scanReview);
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.dockDark,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          child: Text(
                            controller.isAnalyzing.value
                                ? 'Menganalisis gambar...'
                                : 'Analisis dengan Gemini AI',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                    ],
                    if (controller.errorMessage.value != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        controller.errorMessage.value!,
                        style: const TextStyle(color: AppColors.alertRed, fontSize: 13),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.paperMuted,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.borderWarm),
                      ),
                      child: const Text(
                        'Mendukung tangkapan layar SIAKAD, KRS, chat WA dosen, dan poster kegiatan. Maksimal 5 gambar per pemindaian.',
                        style: TextStyle(fontSize: 13, color: AppColors.inkSecondary),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
