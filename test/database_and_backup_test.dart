import 'package:flutter_test/flutter_test.dart';
import 'package:scheduly/app/core/utils/duplicate_detector_util.dart';
import 'package:scheduly/app/models/entities.dart';
import 'package:scheduly/app/models/enums.dart';
import 'package:scheduly/app/models/scan_candidate_models.dart';
import 'package:scheduly/app/models/user_settings.dart';

void main() {
  test('entity toMap and fromMap round-trip preserves fields cleanly', () {
    final now = DateTime(2026, 12, 8, 9, 0).millisecondsSinceEpoch;
    final task = TaskItem(
      id: 7,
      spaceId: 2,
      title: 'Laporan Proyek Akhir',
      notes: 'Format Unsoed',
      deadlineMs: now,
      hasTime: true,
      priority: TaskPriority.high,
      status: TaskStatus.inProgress,
      source: TaskSource.campusSync,
      createdAtMs: now,
    );

    final restored = TaskItem.fromMap(task.toMap());
    expect(restored.id, 7);
    expect(restored.title, 'Laporan Proyek Akhir');
    expect(restored.priority, TaskPriority.high);
    expect(restored.status, TaskStatus.inProgress);
    expect(restored.source, TaskSource.campusSync);
    expect(restored.hasTime, isTrue);
  });

  test('DuplicateDetectorUtil flags matching courses and tasks', () {
    const existingCourses = [
      CourseWithSessions(
        course: Course(id: 1, spaceId: 2, name: 'Pemrograman Mobile', code: 'IF2301'),
        sessions: [
          ClassSession(courseId: 1, dayOfWeek: 2, startTime: '08:00', endTime: '09:40'),
        ],
      ),
    ];
    final existingTasks = [
      TaskItem(id: 1, spaceId: 2, title: 'Quiz Routing', createdAtMs: 1000),
    ];

    final checkedSched = DuplicateDetectorUtil.checkScheduleDuplicates(
      const [
        ScanScheduleCandidate(
          id: 's1',
          courseName: 'Pemrograman Mobile',
          dayOfWeek: 2,
          startTime: '08:00',
          endTime: '09:40',
        ),
      ],
      existingCourses,
    );
    expect(checkedSched.first.isDuplicate, isTrue);
    expect(checkedSched.first.isSelected, isFalse);

    final checkedTasks = DuplicateDetectorUtil.checkTaskDuplicates(
      const [ScanTaskCandidate(id: 't1', title: 'Quiz Routing')],
      existingTasks,
    );
    expect(checkedTasks.first.isDuplicate, isTrue);
    expect(checkedTasks.first.isSelected, isFalse);
  });

  test('UserSettings generates clean two-letter initials', () {
    const s = UserSettings(userName: 'Ali Muhammad Firdaus');
    expect(s.initials, 'AM');
  });
}
