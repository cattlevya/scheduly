import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/utils/ics_calendar_parser.dart';
import '../models/campus_sync_models.dart';
import '../models/enums.dart';

class MoodleEldiruService {
  static const String baseUrl = 'https://eldiru.unsoed.ac.id/webservice/rest/server.php';

  final http.Client _client;
  final IcsCalendarParser _icsParser;

  MoodleEldiruService({http.Client? client, IcsCalendarParser? icsParser})
      : _client = client ?? http.Client(),
        _icsParser = icsParser ?? IcsCalendarParser();

  Future<CampusSyncBundle> syncWithToken(String token) async {
    final siteInfo = await _callFunction(token, 'core_webservice_get_site_info');
    final userId = (siteInfo['userid'] as num?)?.toInt();
    final fullName = (siteInfo['fullname'] as String?)?.trim();
    final username = (siteInfo['username'] as String?)?.trim().toUpperCase();

    final coursesRaw = userId != null
        ? await _callFunctionList(token, 'core_enrol_get_users_courses', {
            'userid': '$userId',
          })
        : <dynamic>[];

    final courses = <SyncedCourseCandidate>[];
    for (var i = 0; i < coursesRaw.length; i++) {
      final c = coursesRaw[i];
      if (c is! Map<String, dynamic>) continue;
      final name = (c['fullname'] as String?) ?? (c['shortname'] as String?) ?? '';
      if (name.trim().isEmpty) continue;
      courses.add(
        SyncedCourseCandidate(
          id: 'moodle_c_${c['id'] ?? i}',
          name: name.trim(),
          code: (c['shortname'] as String?)?.trim(),
        ),
      );
    }

    final nowSec = DateTime.now().millisecondsSinceEpoch ~/ 1000 - 86400;
    final eventsObj = await _callFunction(
      token,
      'core_calendar_get_action_events_by_timesort',
      extra: {'timesortfrom': '$nowSec', 'limitnum': '50'},
    );
    final eventsList = (eventsObj['events'] as List?) ?? const [];
    final tasks = <SyncedTaskCandidate>[];
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    const urgentMs = 48 * 3600 * 1000;

    for (var i = 0; i < eventsList.length; i++) {
      final ev = eventsList[i];
      if (ev is! Map<String, dynamic>) continue;
      final title = (ev['name'] as String?)?.trim() ?? '';
      if (title.isEmpty) continue;
      final timesort = (ev['timesort'] as num?)?.toInt();
      final deadlineMs = timesort != null ? timesort * 1000 : null;
      final urgent = deadlineMs != null &&
          (deadlineMs - nowMs) >= 0 &&
          (deadlineMs - nowMs) <= urgentMs;
      final courseMap = ev['course'] as Map<String, dynamic>?;
      final courseName = (courseMap?['fullname'] as String?) ??
          (courseMap?['shortname'] as String?);
      final rawDesc = ((ev['description'] as String?) ?? '')
          .replaceAll(RegExp(r'<[^>]+>'), ' ')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();

      tasks.add(
        SyncedTaskCandidate(
          id: 'moodle_t_${ev['id'] ?? i}',
          title: title,
          courseName: courseName?.trim(),
          deadlineEpochMs: deadlineMs,
          notes: rawDesc.isEmpty
              ? null
              : (rawDesc.length > 180 ? rawDesc.substring(0, 180) : rawDesc),
          priority: urgent ? TaskPriority.high : TaskPriority.medium,
        ),
      );
    }

    return CampusSyncBundle(
      portal: CampusPortal.eldiru,
      profile: (fullName != null || username != null)
          ? SyncedProfileCandidate(name: fullName, nim: username)
          : null,
      courses: courses,
      tasks: tasks,
    );
  }

  Future<CampusSyncBundle> syncWithIcsUrl(String url) async {
    final resp = await _client.get(Uri.parse(url.trim()));
    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw Exception('Gagal mengunduh iCal eLDirU (HTTP ${resp.statusCode})');
    }
    return _icsParser.parse(resp.body, portal: CampusPortal.eldiru);
  }

  Future<Map<String, dynamic>> _callFunction(
    String token,
    String fn, {
    Map<String, String> extra = const {},
  }) async {
    final resp = await _client.post(
      Uri.parse(baseUrl),
      body: {
        'wstoken': token,
        'wsfunction': fn,
        'moodlewsrestformat': 'json',
        ...extra,
      },
    );
    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw Exception('HTTP ${resp.statusCode} saat memanggil $fn');
    }
    final decoded = jsonDecode(resp.body);
    if (decoded is Map<String, dynamic>) {
      if (decoded.containsKey('exception')) {
        throw Exception(decoded['message'] ?? 'Token Moodle tidak valid');
      }
      return decoded;
    }
    return const {};
  }

  Future<List<dynamic>> _callFunctionList(
    String token,
    String fn,
    Map<String, String> extra,
  ) async {
    final resp = await _client.post(
      Uri.parse(baseUrl),
      body: {
        'wstoken': token,
        'wsfunction': fn,
        'moodlewsrestformat': 'json',
        ...extra,
      },
    );
    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw Exception('HTTP ${resp.statusCode} saat memanggil $fn');
    }
    final decoded = jsonDecode(resp.body);
    if (decoded is Map<String, dynamic> && decoded.containsKey('exception')) {
      throw Exception(decoded['message'] ?? 'Token Moodle tidak valid');
    }
    return decoded is List ? decoded : const [];
  }
}
