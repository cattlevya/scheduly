import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/space_detail_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/calendar_buddy_mascot.dart';
import '../../core/widgets/cozy_checkbox.dart';
import '../../models/enums.dart';
import 'space_detail_sheets.dart';

class SpaceDetailView extends StatefulWidget {
  const SpaceDetailView({super.key});

  @override
  State<SpaceDetailView> createState() => _SpaceDetailViewState();
}

class _SpaceDetailViewState extends State<SpaceDetailView> {
  final SpaceDetailController controller = Get.find<SpaceDetailController>();

  @override
  void initState() {
    super.initState();
    final arg = Get.arguments;
    final spaceId = arg is int ? arg : 1;
    controller.initSpace(spaceId);
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final sp = controller.space.value;
      if (sp == null) {
        return const Scaffold(
          backgroundColor: AppColors.paperCream,
          body: Center(child: CircularProgressIndicator()),
        );
      }

      final tab = controller.activeTab.value;
      return Scaffold(
        backgroundColor: AppColors.paperCream,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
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
                    Expanded(
                      child: Text(
                        sp.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.skyWash,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.skyBorder),
                      ),
                      child: Text(
                        sp.type.name[0].toUpperCase() + sp.type.name.substring(1),
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const CalendarBuddyMascot(mood: MascotMood.wink, size: 42),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borderWarm),
                  ),
                  child: Row(
                    children: [
                      for (final entry in [
                        (0, 'Ringkasan'),
                        (1, 'Proker'),
                        (2, 'Tugas'),
                        (3, 'Jadwal'),
                      ])
                        Expanded(
                          child: GestureDetector(
                            onTap: () => controller.activeTab.value = entry.$1,
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              decoration: BoxDecoration(
                                color: tab == entry.$1
                                    ? AppColors.slateBlueDeep
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                entry.$2,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: tab == entry.$1 ? Colors.white : AppColors.inkSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  children: [
                    if (tab == 0) _OverviewTab(controller: controller),
                    if (tab == 1) _ProkerTab(controller: controller),
                    if (tab == 2) _SpaceTasksTab(controller: controller),
                    if (tab == 3) _EventsTab(controller: controller),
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

class _OverviewTab extends StatelessWidget {
  final SpaceDetailController controller;

  const _OverviewTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Divisi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            TextButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => const AddDivisionSheet(),
              ),
              child: const Text('+ Divisi', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ],
        ),
        if (controller.divisions.isEmpty)
          const Text(
            'Belum ada divisi.',
            style: TextStyle(fontSize: 13, color: AppColors.inkSecondary),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final d in controller.divisions)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: pastelColorForKey(d.colorKey ?? 'sky'),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderWarm),
                  ),
                  child: Text(
                    d.name,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                ),
            ],
          ),
        const SizedBox(height: 18),
        const Text(
          'Kepanitiaan & Sub-Folder',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        if (controller.childSpaces.isEmpty)
          const Text(
            'Belum ada kepanitiaan atau sub-folder.',
            style: TextStyle(fontSize: 13, color: AppColors.inkSecondary),
          ),
        const SizedBox(height: 18),
        Row(
          children: [
            _StatCard(
              count: controller.prokers.length,
              label: 'Proker',
              bg: AppColors.skyWash,
            ),
            const SizedBox(width: 10),
            _StatCard(
              count: controller.tasks.length,
              label: 'Tugas',
              bg: AppColors.butterWarm,
            ),
            const SizedBox(width: 10),
            _StatCard(
              count: controller.events.length,
              label: 'Kegiatan',
              bg: AppColors.pastelMint,
            ),
          ],
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final int count;
  final String label;
  final Color bg;

  const _StatCard({required this.count, required this.label, required this.bg});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.borderWarm),
        ),
        child: Column(
          children: [
            Text('$count', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 12.5, color: AppColors.inkSecondary)),
          ],
        ),
      ),
    );
  }
}

class _ProkerTab extends StatelessWidget {
  final SpaceDetailController controller;

  const _ProkerTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    final filter = controller.prokerStatusFilter.value;
    final items = filter == null
        ? controller.prokers
        : controller.prokers.where((p) => p.status == filter).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      label: const Text('Semua'),
                      selected: filter == null,
                      onSelected: (_) => controller.prokerStatusFilter.value = null,
                    ),
                    const SizedBox(width: 6),
                    for (final st in ProkerStatus.values) ...[
                      ChoiceChip(
                        label: Text(st.name[0].toUpperCase() + st.name.substring(1)),
                        selected: filter == st,
                        onSelected: (_) => controller.prokerStatusFilter.value = st,
                      ),
                      const SizedBox(width: 6),
                    ],
                  ],
                ),
              ),
            ),
            TextButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => const AddProkerSheet(),
              ),
              child: const Text('+ Proker', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (items.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(child: Text('Belum ada program kerja')),
          )
        else
          for (final p in items)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderWarm),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          p.name,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.skyWash,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          p.status.name.toUpperCase(),
                          style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                  if (p.description != null) ...[
                    const SizedBox(height: 4),
                    Text(p.description!, style: const TextStyle(fontSize: 13)),
                  ],
                ],
              ),
            ),
      ],
    );
  }
}

class _SpaceTasksTab extends StatelessWidget {
  final SpaceDetailController controller;

  const _SpaceTasksTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => const AddSpaceTaskSheet(),
            ),
            child: const Text('+ Tugas Organisasi', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ),
        if (controller.tasks.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(child: Text('Belum ada tugas di folder ini')),
          )
        else
          for (final t in controller.tasks)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderWarm),
              ),
              child: Row(
                children: [
                  CozyCheckbox(
                    checked: t.status == TaskStatus.done,
                    onTap: () => controller.toggleTask(t),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      t.title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}

class _EventsTab extends StatelessWidget {
  final SpaceDetailController controller;

  const _EventsTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => const AddSpaceEventSheet(),
            ),
            child: const Text('+ Kegiatan', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ),
        if (controller.events.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(child: Text('Belum ada agenda kegiatan')),
          )
        else
          for (final e in controller.events)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderWarm),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(
                    e.location ?? e.type.name.toUpperCase(),
                    style: const TextStyle(fontSize: 12.5, color: AppColors.inkSecondary),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}
