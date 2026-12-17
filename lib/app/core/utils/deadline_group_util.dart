import '../../models/enums.dart';

class DeadlineGroupUtil {
  DeadlineGroupUtil._();

  static DeadlineGroup classify({
    required int? deadlineMs,
    required bool hasTime,
    DateTime? now,
  }) {
    if (deadlineMs == null) return DeadlineGroup.noDeadline;

    final current = now ?? DateTime.now();
    final today = DateTime(current.year, current.month, current.day);
    final dl = DateTime.fromMillisecondsSinceEpoch(deadlineMs);
    final taskDate = DateTime(dl.year, dl.month, dl.day);

    if (taskDate.isBefore(today)) {
      return DeadlineGroup.overdue;
    }
    if (taskDate == today) {
      if (hasTime && dl.isBefore(current)) {
        return DeadlineGroup.overdue;
      }
      return DeadlineGroup.today;
    }

    // End of week = upcoming Sunday (weekday 7 in Dart DateTime)
    final daysUntilSunday = DateTime.sunday - today.weekday;
    final endOfWeek = today.add(Duration(days: daysUntilSunday));
    if (!taskDate.isAfter(endOfWeek)) {
      return DeadlineGroup.thisWeek;
    }
    return DeadlineGroup.later;
  }
}
