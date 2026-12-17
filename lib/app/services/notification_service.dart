import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/entities.dart';
import '../models/enums.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    tz.initializeTimeZones();
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidInit);
    await _plugin.initialize(settings);
    _initialized = true;
  }

  Future<void> rescheduleAll({
    required bool enabled,
    required int offsetMinutes,
    required List<TaskItem> tasks,
    required List<CourseWithSessions> courses,
  }) async {
    try {
      await init();
      await _plugin.cancelAll();
      if (!enabled) return;

      final now = DateTime.now();
      for (final task in tasks) {
        if (task.status == TaskStatus.done || task.deadlineMs == null) continue;
        final trigger = DateTime.fromMillisecondsSinceEpoch(task.deadlineMs!)
            .subtract(Duration(minutes: offsetMinutes));
        if (trigger.isAfter(now)) {
          await _scheduleOne(
            id: task.id,
            title: 'Pengingat Tugas',
            body: task.title,
            when: trigger,
          );
        }
      }

      for (final cws in courses) {
        for (final s in cws.sessions) {
          final nextClass = _nextOccurrence(s.dayOfWeek, s.startTime, now);
          final trigger = nextClass.subtract(Duration(minutes: offsetMinutes));
          if (trigger.isAfter(now)) {
            await _scheduleOne(
              id: 1000000 + s.id,
              title: 'Kelas ${cws.course.name}',
              body: '${s.startTime} · ${s.room ?? cws.course.room ?? 'Kampus'}',
              when: trigger,
            );
          }
        }
      }
    } catch (_) {
      // Widget/unit tests without Android platform channel safely ignore notification calls.
    }
  }

  Future<void> _scheduleOne({
    required int id,
    required String title,
    required String body,
    required DateTime when,
  }) async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'scheduly_reminders',
        'Pengingat Jadwal & Tugas',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(when, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  DateTime _nextOccurrence(int dayOfWeek, String startTime, DateTime from) {
    final parts = startTime.split(':');
    final h = int.tryParse(parts[0]) ?? 8;
    final m = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    var daysAhead = (dayOfWeek - from.weekday) % 7;
    if (daysAhead < 0) daysAhead += 7;
    var candidate = DateTime(from.year, from.month, from.day, h, m)
        .add(Duration(days: daysAhead));
    if (!candidate.isAfter(from)) {
      candidate = candidate.add(const Duration(days: 7));
    }
    return candidate;
  }
}
