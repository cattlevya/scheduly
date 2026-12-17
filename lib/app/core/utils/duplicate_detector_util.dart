import '../../models/entities.dart';
import '../../models/scan_candidate_models.dart';

class DuplicateDetectorUtil {
  DuplicateDetectorUtil._();

  static List<ScanScheduleCandidate> checkScheduleDuplicates(
    List<ScanScheduleCandidate> candidates,
    List<CourseWithSessions> existingCourses,
  ) {
    return candidates.map((candidate) {
      final normName = candidate.courseName.trim().toLowerCase();
      final duplicate = existingCourses.any((item) {
        final existingName = item.course.name.trim().toLowerCase();
        final sameName = existingName == normName ||
            (candidate.courseCode != null &&
                item.course.code != null &&
                candidate.courseCode!.trim().toLowerCase() ==
                    item.course.code!.trim().toLowerCase());
        if (!sameName) return false;
        return item.sessions.any(
          (s) =>
              s.dayOfWeek == candidate.dayOfWeek &&
              s.startTime == candidate.startTime,
        );
      });

      if (!duplicate) return candidate;
      return candidate.copyWith(
        isDuplicate: true,
        duplicateWarning:
            "Jadwal '${candidate.courseName}' pada jam ${candidate.startTime} sudah tersimpan.",
        isSelected: false,
      );
    }).toList();
  }

  static List<ScanTaskCandidate> checkTaskDuplicates(
    List<ScanTaskCandidate> candidates,
    List<TaskItem> existingTasks,
  ) {
    return candidates.map((candidate) {
      final normTitle = candidate.title.trim().toLowerCase();
      final duplicate = existingTasks.any((t) {
        final sameTitle = t.title.trim().toLowerCase() == normTitle;
        if (!sameTitle) return false;
        if (candidate.deadlineDateIso == null && t.deadlineMs == null) {
          return true;
        }
        if (candidate.deadlineDateIso != null && t.deadlineMs != null) {
          final dt = DateTime.fromMillisecondsSinceEpoch(t.deadlineMs!);
          final iso =
              '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
          return iso == candidate.deadlineDateIso;
        }
        return false;
      });

      if (!duplicate) return candidate;
      return candidate.copyWith(
        isDuplicate: true,
        duplicateWarning:
            "Tugas '${candidate.title}' sudah ada dengan batas waktu yang serupa.",
        isSelected: false,
      );
    }).toList();
  }
}
