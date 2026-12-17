import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/spaces_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/calendar_buddy_mascot.dart';
import '../../models/enums.dart';
import '../../routes/app_routes.dart';
import '../tasks/add_space_sheet.dart';

class SpacesView extends GetView<SpacesController> {
  const SpacesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return ListView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 110),
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Folder',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
                ),
              ),
              const CalendarBuddyMascot(mood: MascotMood.happy, size: 44),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => const AddSpaceSheet(),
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
          const SizedBox(height: 16),
          for (final sp in controller.spaces)
            GestureDetector(
              onTap: () => Get.toNamed(AppRoutes.spaceDetail, arguments: sp.id),
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceWarm,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.borderWarm),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: pastelColorForKey(sp.colorKey),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.folder_outlined, color: AppColors.inkCharcoal),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            sp.name,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            _typeLabel(sp.type),
                            style: const TextStyle(fontSize: 13, color: AppColors.inkSecondary),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: AppColors.inkSecondary),
                  ],
                ),
              ),
            ),
        ],
      );
    });
  }

  String _typeLabel(SpaceType t) {
    switch (t) {
      case SpaceType.organisasi:
        return 'Organisasi';
      case SpaceType.kepanitiaan:
        return 'Kepanitiaan';
      case SpaceType.kuliah:
        return 'Kuliah';
      case SpaceType.pribadi:
        return 'Pribadi';
      case SpaceType.custom:
        return 'Lainnya';
    }
  }
}
