enum SpaceType { kuliah, organisasi, kepanitiaan, pribadi, custom }

enum ProkerStatus { rencana, berjalan, selesai }

enum EventType { rapat, proker, acara, deadline, lainnya }

enum TaskPriority { low, medium, high }

enum TaskStatus { todo, inProgress, done }

enum TaskSource { manual, aiScan, campusSync }

enum ReminderTargetType { task, classSession, event }

enum DeadlineGroup { overdue, today, thisWeek, later, noDeadline }

extension EnumDbCodec<T extends Enum> on Iterable<T> {
  T byNameOr(String? raw, T fallback) {
    if (raw == null) return fallback;
    final norm = raw.trim().toLowerCase().replaceAll('_', '');
    for (final v in this) {
      if (v.name.toLowerCase() == norm) return v;
    }
    return fallback;
  }
}
