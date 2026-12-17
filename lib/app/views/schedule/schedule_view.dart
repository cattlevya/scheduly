import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/schedule_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/calendar_buddy_mascot.dart';
import '../../models/entities.dart';
import '../../routes/app_routes.dart';
import 'add_course_sheet.dart';
import 'semester_sheet.dart';

class ScheduleView extends GetView<ScheduleController> {
  const ScheduleView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isWeek = controller.isWeekMode.value;
      final semName = controller.activeSemester.value?.name ?? 'Atur Semester';
      final hasConflict = controller.daySessions.any((s) => s.totalConflicts > 1);

      return ListView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 110),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Jadwal',
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    GestureDetector(
                      onTap: () => showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => const SemesterSheet(),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.butterWarm,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.borderWarm),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.date_range_outlined, size: 15),
                            const SizedBox(width: 6),
                            Text(
                              semName,
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              CalendarBuddyMascot(
                mood: hasConflict ? MascotMood.alert : MascotMood.happy,
                size: 46,
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => Get.toNamed(AppRoutes.scan),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.butterWarm,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.borderWarm),
                  ),
                  child: const Icon(Icons.photo_camera_outlined, color: AppColors.inkCharcoal),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => const AddCourseSheet(),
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
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderWarm),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _SegmentButton(
                    label: 'Hari',
                    active: !isWeek,
                    onTap: () => controller.toggleMode(false),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: _SegmentButton(
                    label: 'Minggu',
                    active: isWeek,
                    onTap: () => controller.toggleMode(true),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (!isWeek)
            _DayTimelineSection(controller: controller)
          else
            _WeekGridSection(
              sessions: controller.allSessions,
              selectedDay: controller.selectedDate.value.weekday,
              onSelectDay: (dow) {
                final base = controller.selectedDate.value;
                final diff = dow - base.weekday;
                controller.selectDate(base.add(Duration(days: diff)));
                controller.toggleMode(false);
              },
            ),
        ],
      );
    });
  }
}

class _SegmentButton extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _SegmentButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: active ? AppColors.butterWarm : AppColors.skyWash,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: active ? AppColors.inkCharcoal : AppColors.inkSecondary,
          ),
        ),
      ),
    );
  }
}

class _DayTimelineSection extends StatelessWidget {
  final ScheduleController controller;

  const _DayTimelineSection({required this.controller});

  @override
  Widget build(BuildContext context) {
    final selDate = controller.selectedDate.value;
    final monday = selDate.subtract(Duration(days: selDate.weekday - 1));
    const labels = ['SEN', 'SEL', 'RAB', 'KAM', 'JUM', 'SAB', 'MIN'];
    final sessions = controller.daySessions;

    return Column(
      children: [
        Row(
          children: List.generate(7, (i) {
            final d = monday.add(Duration(days: i));
            final active = d.day == selDate.day && d.month == selDate.month;
            return Expanded(
              child: GestureDetector(
                onTap: () => controller.selectDate(d),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: active ? AppColors.paperMuted : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: active ? Border.all(color: AppColors.borderWarm) : null,
                  ),
                  child: Column(
                    children: [
                      Text('${d.day}', style: const TextStyle(fontWeight: FontWeight.w800)),
                      Text(
                        labels[i],
                        style: const TextStyle(fontSize: 11, color: AppColors.inkSecondary),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 16),
        if (sessions.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 42),
            child: Column(
              children: [
                const CalendarBuddyMascot(mood: MascotMood.happy, size: 78),
                const SizedBox(height: 14),
                const Text(
                  'Tidak Ada Jadwal Kelas',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Hari ini bebas kelas. Nikmati waktu luang atau cicil tugasmu!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: AppColors.inkSecondary),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => const AddCourseSheet(),
                  ),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Tambah Jadwal Kelas'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.slateBlueDeep,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ],
            ),
          )
        else
          _TimelineGrid(sessions: sessions),
      ],
    );
  }
}

class _TimelineGrid extends StatelessWidget {
  final List<ClassSessionUiModel> sessions;

  const _TimelineGrid({required this.sessions});

  @override
  Widget build(BuildContext context) {
    const startHour = 7;
    const endHour = 18;
    const hourHeight = 68.0;
    const leftAxisWidth = 54.0;
    final totalHeight = (endHour - startHour + 1) * hourHeight;

    return SizedBox(
      height: totalHeight,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final canvasWidth = constraints.maxWidth - leftAxisWidth;
          return Stack(
            children: [
              for (var h = startHour; h <= endHour; h++)
                Positioned(
                  top: (h - startHour) * hourHeight,
                  left: 0,
                  right: 0,
                  child: Row(
                    children: [
                      SizedBox(
                        width: leftAxisWidth,
                        child: Text(
                          '${h.toString().padLeft(2, '0')}:00',
                          style: const TextStyle(fontSize: 12, color: AppColors.inkSecondary),
                        ),
                      ),
                      const Expanded(child: Divider(color: AppColors.borderWarm, thickness: 0.6)),
                    ],
                  ),
                ),
              for (final s in sessions) _buildSessionBox(s, startHour, hourHeight, leftAxisWidth, canvasWidth),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSessionBox(
    ClassSessionUiModel s,
    int startHour,
    double hourHeight,
    double leftAxisWidth,
    double canvasWidth,
  ) {
    final top = ((s.startMinutes - startHour * 60) / 60.0) * hourHeight + 6;
    final durationMins = (s.endMinutes - s.startMinutes).clamp(45, 360);
    final height = (durationMins / 60.0) * hourHeight;
    final trackW = (canvasWidth - (s.totalConflicts - 1) * 6) / s.totalConflicts;
    final left = leftAxisWidth + s.conflictIndex * (trackW + 6);
    final isConflict = s.totalConflicts > 1;

    return Positioned(
      top: top < 0 ? 0 : top,
      left: left,
      width: trackW,
      height: height,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: pastelColorForKey(s.colorKey),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isConflict ? AppColors.alertRed : AppColors.slateBlueDeep,
            width: isConflict ? 1.6 : 1.1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${s.startTime} - ${s.endTime}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                  ),
                ),
                if (isConflict)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.alertRoseBg,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.alertRed),
                    ),
                    child: const Icon(
                      Icons.warning_amber_rounded,
                      size: 13,
                      color: AppColors.alertRed,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              s.courseName,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 2),
            Text(
              [s.room, s.courseCode].whereType<String>().join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11.5, color: AppColors.inkSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekGridSection extends StatelessWidget {
  final List<ClassSessionUiModel> sessions;
  final int selectedDay;
  final ValueChanged<int> onSelectDay;

  const _WeekGridSection({
    required this.sessions,
    required this.selectedDay,
    required this.onSelectDay,
  });

  @override
  Widget build(BuildContext context) {
    const days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderWarm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SizedBox(width: 30),
              for (var i = 0; i < 6; i++)
                Expanded(
                  child: GestureDetector(
                    onTap: () => onSelectDay(i + 1),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: selectedDay == i + 1 ? AppColors.paperMuted : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        days[i],
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const Divider(color: AppColors.borderWarm),
          SizedBox(
            height: 360,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final colW = (constraints.maxWidth - 30) / 6;
                return Stack(
                  children: [
                    for (var h = 8; h <= 16; h += 2)
                      Positioned(
                        top: (h - 8) * 40.0,
                        left: 0,
                        right: 0,
                        child: Row(
                          children: [
                            SizedBox(
                              width: 30,
                              child: Text(
                                h.toString().padLeft(2, '0'),
                                style: const TextStyle(fontSize: 11, color: AppColors.inkSecondary),
                              ),
                            ),
                            const Expanded(child: Divider(color: AppColors.borderWarm, thickness: 0.4)),
                          ],
                        ),
                      ),
                    for (final s in sessions.where((e) => e.dayOfWeek <= 6))
                      Positioned(
                        top: ((s.startMinutes - 8 * 60) / 60.0).clamp(0, 8) * 40.0,
                        left: 30 + (s.dayOfWeek - 1) * colW + 2,
                        width: colW - 4,
                        height: ((s.endMinutes - s.startMinutes) / 60.0).clamp(1.0, 4.0) * 40.0,
                        child: GestureDetector(
                          onTap: () => onSelectDay(s.dayOfWeek),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: pastelColorForKey(s.colorKey),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: s.totalConflicts > 1
                                    ? AppColors.alertRed
                                    : AppColors.borderWarm,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.courseCode ?? s.courseName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800),
                                ),
                                Text(
                                  s.room ?? '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 9.5, color: AppColors.inkSecondary),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Ketuk hari untuk lihat rincian jam dan ruang.',
            style: TextStyle(fontSize: 11.5, color: AppColors.inkSecondary),
          ),
        ],
      ),
    );
  }
}
