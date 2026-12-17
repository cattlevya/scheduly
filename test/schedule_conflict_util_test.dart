import 'package:flutter_test/flutter_test.dart';
import 'package:scheduly/app/core/utils/schedule_conflict_util.dart';
import 'package:scheduly/app/models/entities.dart';

void main() {
  test('detects overlapping sessions on the same day into separate tracks', () {
    const s1 = ClassSessionUiModel(
      sessionId: 1,
      courseId: 1,
      courseName: 'Pemrograman Mobile',
      colorKey: 'sky',
      dayOfWeek: 2,
      startTime: '08:00',
      endTime: '09:40',
    );
    const s2 = ClassSessionUiModel(
      sessionId: 2,
      courseId: 2,
      courseName: 'Basis Data',
      colorKey: 'mint',
      dayOfWeek: 2,
      startTime: '08:30',
      endTime: '10:00',
    );
    const s3 = ClassSessionUiModel(
      sessionId: 3,
      courseId: 3,
      courseName: 'Jaringan Komputer',
      colorKey: 'butter',
      dayOfWeek: 2,
      startTime: '13:00',
      endTime: '14:40',
    );

    final out = ScheduleConflictUtil.calculateConflicts([s1, s2, s3]);
    expect(out.length, 3);
    expect(out[0].totalConflicts, 2);
    expect(out[1].totalConflicts, 2);
    expect(out[0].conflictIndex != out[1].conflictIndex, isTrue);
    expect(out[2].totalConflicts, 1);
  });
}
