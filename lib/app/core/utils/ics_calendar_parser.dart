import '../../models/campus_sync_models.dart';
import '../../models/enums.dart';

class IcsCalendarParser {
  CampusSyncBundle parse(
    String rawIcs, {
    CampusPortal portal = CampusPortal.eldiru,
  }) {
    final unfolded = _unfoldLines(rawIcs);
    final tasks = <SyncedTaskCandidate>[];
    final courseNames = <String>{};

    var inEvent = false;
    final fields = <String, String>{};
    var index = 0;

    for (final line in unfolded) {
      final upper = line.toUpperCase();
      if (upper == 'BEGIN:VEVENT') {
        inEvent = true;
        fields.clear();
      } else if (upper == 'END:VEVENT') {
        if (inEvent) {
          final task = _buildTaskFromFields(fields, index++);
          if (task != null) {
            tasks.add(task);
            final cname = task.courseName;
            if (cname != null && cname.isNotEmpty) {
              courseNames.add(cname);
            }
          }
        }
        inEvent = false;
        fields.clear();
      } else if (inEvent) {
        final colonIdx = _findUnquotedColon(line);
        if (colonIdx > 0) {
          final rawHeader = line.substring(0, colonIdx);
          final semiIdx = rawHeader.indexOf(';');
          final baseKey = (semiIdx >= 0 ? rawHeader.substring(0, semiIdx) : rawHeader)
              .toUpperCase();
          final value = line.substring(colonIdx + 1);
          fields[rawHeader.toUpperCase()] = value;
          fields.putIfAbsent(baseKey, () => value);
        }
      }
    }

    final courses = courseNames
        .toList()
        .asMap()
        .entries
        .map((e) => SyncedCourseCandidate(id: 'ics_course_${e.key}', name: e.value))
        .toList();

    return CampusSyncBundle(portal: portal, courses: courses, tasks: tasks);
  }

  int _findUnquotedColon(String line) {
    var inQuotes = false;
    for (var i = 0; i < line.length; i++) {
      final ch = line[i];
      if (ch == '"') {
        inQuotes = !inQuotes;
      } else if (ch == ':' && !inQuotes) {
        return i;
      }
    }
    return -1;
  }

  SyncedTaskCandidate? _buildTaskFromFields(Map<String, String> fields, int index) {
    final summary = _unescapeIcsText(fields['SUMMARY'] ?? '').trim();
    if (summary.isEmpty) return null;

    final rawCourse = _unescapeIcsText(fields['CATEGORIES'] ?? '').trim();
    final courseName = rawCourse.isEmpty ? null : rawCourse;
    final rawDesc = _unescapeIcsText(fields['DESCRIPTION'] ?? '').trim();
    final notes = rawDesc.isEmpty ? null : rawDesc;
    final uidRaw = (fields['UID'] ?? '').trim();
    final uid = uidRaw.isEmpty ? 'ics_event' : uidRaw;

    String? dateKey;
    for (final prefix in ['DUE', 'DTEND', 'DTSTART']) {
      for (final k in fields.keys) {
        if (k == prefix || k.startsWith('$prefix;')) {
          dateKey = k;
          break;
        }
      }
      if (dateKey != null) break;
    }

    final deadlineMs =
        dateKey != null ? parseIcsDateToEpochMs(dateKey, fields[dateKey] ?? '') : null;

    final lowerSummary = summary.toLowerCase();
    final urgentKeyword = ['uts', 'uas', 'kuis', 'quiz', 'ujian', 'deadline']
        .any(lowerSummary.contains);

    var dueSoon = false;
    if (deadlineMs != null) {
      final hoursLeft = DateTime.fromMillisecondsSinceEpoch(deadlineMs)
          .difference(DateTime.now())
          .inHours;
      dueSoon = hoursLeft >= -24 && hoursLeft <= 48;
    }

    return SyncedTaskCandidate(
      id: '${uid}_$index',
      title: summary,
      courseName: courseName,
      deadlineEpochMs: deadlineMs,
      notes: notes,
      priority: (urgentKeyword || dueSoon) ? TaskPriority.high : TaskPriority.medium,
    );
  }

  int? parseIcsDateToEpochMs(String rawKey, String rawValue) {
    final v = rawValue.trim();
    if (v.isEmpty) return null;

    try {
      if (v.endsWith('Z') && v.length >= 16) {
        final dt = _parseBasicDateTime(v.substring(0, 15), isUtc: true);
        return dt.millisecondsSinceEpoch;
      }
      if (v.contains('T') && v.length >= 15) {
        final dt = _parseBasicDateTime(v.substring(0, 15), isUtc: false);
        return dt.millisecondsSinceEpoch;
      }
      if (v.length >= 8) {
        final y = int.parse(v.substring(0, 4));
        final m = int.parse(v.substring(4, 6));
        final d = int.parse(v.substring(6, 8));
        return DateTime(y, m, d, 23, 59).millisecondsSinceEpoch;
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  DateTime _parseBasicDateTime(String s, {required bool isUtc}) {
    final y = int.parse(s.substring(0, 4));
    final m = int.parse(s.substring(4, 6));
    final d = int.parse(s.substring(6, 8));
    final hh = int.parse(s.substring(9, 11));
    final mm = int.parse(s.substring(11, 13));
    final ss = int.parse(s.substring(13, 15));
    return isUtc ? DateTime.utc(y, m, d, hh, mm, ss) : DateTime(y, m, d, hh, mm, ss);
  }

  // RFC-5545 allows long content lines to wrap onto continuation lines starting with space or tab.
  List<String> _unfoldLines(String raw) {
    final lines = raw.replaceAll('\r\n', '\n').replaceAll('\r', '\n').split('\n');
    final result = <String>[];
    for (final line in lines) {
      if ((line.startsWith(' ') || line.startsWith('\t')) && result.isNotEmpty) {
        result[result.length - 1] = result.last + line.substring(1);
      } else if (line.trim().isNotEmpty) {
        result.add(line);
      }
    }
    return result;
  }

  String _unescapeIcsText(String text) {
    return text
        .replaceAll(r'\n', '\n')
        .replaceAll(r'\N', '\n')
        .replaceAll(r'\,', ',')
        .replaceAll(r'\;', ';')
        .replaceAll(r'\\', r'\');
  }
}
