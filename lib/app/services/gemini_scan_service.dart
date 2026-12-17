import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../models/enums.dart';
import '../models/scan_candidate_models.dart';

class GeminiScanService {
  final http.Client _client;

  GeminiScanService({http.Client? client}) : _client = client ?? http.Client();

  String buildSystemPrompt({
    required String spaceName,
    required List<String> existingCourseNames,
  }) {
    final now = DateTime.now();
    const weekdays = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    final todayIso =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final dayStr = weekdays[now.weekday - 1];
    final coursesContext = existingCourseNames.isEmpty
        ? ''
        : 'Mata kuliah terdaftar: ${existingCourseNames.join(', ')}.';

    return '''
Kamu adalah asisten cerdas yang mengekstrak data jadwal kuliah dan tugas akademik dari screenshot mahasiswa Indonesia (SIAKAD, Teraversa, Google Calendar, WhatsApp/Telegram, eLDirU Moodle).
Hari ini: $dayStr, $todayIso.
Space tujuan: '$spaceName'. $coursesContext

Kembalikan HANYA JSON valid sesuai skema berikut tanpa teks tambahan:
{
  "schedules": [
    {
      "courseName": "Nama mata kuliah",
      "courseCode": "Kode (opsional/null)",
      "dayOfWeek": 1,
      "startTime": "08:00",
      "endTime": "09:40",
      "room": "Ruang (opsional/null)",
      "lecturer": "Dosen (opsional/null)",
      "sks": 3,
      "sourceSnippet": "Kutipan singkat",
      "confidence": 0.95
    }
  ],
  "tasks": [
    {
      "title": "Judul tugas",
      "courseName": "Matkul terkait (opsional/null)",
      "description": "Deskripsi (opsional/null)",
      "deadlineDate": "YYYY-MM-DD (opsional/null)",
      "deadlineTime": "HH:mm (opsional/null)",
      "priorityHint": "LOW / MEDIUM / HIGH",
      "sourceSnippet": "Kutipan singkat",
      "confidence": 0.95
    }
  ],
  "warnings": []
}
Catatan: dayOfWeek 1=Senin..7=Minggu.
''';
  }

  Future<(bool ok, String message)> testConnection({
    required String apiKey,
    required String model,
  }) async {
    final trimmed = apiKey.trim();
    if (trimmed.isEmpty) {
      return (false, 'API key Gemini masih kosong.');
    }
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent',
    );
    try {
      final resp = await _client.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'x-goog-api-key': trimmed,
        },
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': 'Balas OK saja.'}
              ]
            }
          ],
          'generationConfig': {'maxOutputTokens': 8},
        }),
      );
      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        return (true, 'Koneksi ke $model berhasil.');
      }
      final err = _extractApiError(resp.body);
      return (false, 'Gagal (${resp.statusCode}): $err');
    } catch (e) {
      return (false, 'Koneksi gagal: $e');
    }
  }

  Future<ScanExtractionResult> extractFromImages({
    required String apiKey,
    required String model,
    required List<Uint8List> imageBytesList,
    required String spaceName,
    required List<String> existingCourseNames,
  }) async {
    final prompt = buildSystemPrompt(
      spaceName: spaceName,
      existingCourseNames: existingCourseNames,
    );
    final parts = <Map<String, dynamic>>[
      {'text': prompt},
      for (final bytes in imageBytesList)
        {
          'inline_data': {
            'mime_type': 'image/jpeg',
            'data': base64Encode(bytes),
          }
        },
    ];

    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent',
    );

    final body = jsonEncode({
      'contents': [
        {'parts': parts}
      ],
      'generationConfig': {
        'temperature': 0.1,
        'responseMimeType': 'application/json',
      },
    });

    for (var attempt = 0; attempt < 2; attempt++) {
      final resp = await _client.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'x-goog-api-key': apiKey.trim(),
        },
        body: body,
      );
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        throw Exception('Gemini HTTP ${resp.statusCode}: ${_extractApiError(resp.body)}');
      }
      final rawText = _extractResponseText(resp.body);
      final parsed = _tryParseResult(rawText);
      if (parsed != null) return parsed;
    }

    throw Exception('Respons JSON dari Gemini tidak dapat diparse.');
  }

  String _extractApiError(String body) {
    try {
      final m = jsonDecode(body) as Map<String, dynamic>;
      final err = m['error'] as Map<String, dynamic>?;
      return (err?['message'] as String?) ?? body;
    } catch (_) {
      return body;
    }
  }

  String _extractResponseText(String rawBody) {
    final m = jsonDecode(rawBody) as Map<String, dynamic>;
    final candidates = m['candidates'] as List?;
    if (candidates == null || candidates.isEmpty) return '';
    final content = (candidates.first as Map<String, dynamic>)['content'] as Map<String, dynamic>?;
    final parts = content?['parts'] as List?;
    if (parts == null || parts.isEmpty) return '';
    return ((parts.first as Map<String, dynamic>)['text'] as String?) ?? '';
  }

  ScanExtractionResult? _tryParseResult(String text) {
    var clean = text.trim();
    if (clean.startsWith('```')) {
      clean = clean
          .replaceFirst(RegExp(r'^```(?:json)?\s*'), '')
          .replaceFirst(RegExp(r'\s*```$'), '')
          .trim();
    }
    try {
      final root = jsonDecode(clean) as Map<String, dynamic>;
      final schedRaw = (root['schedules'] as List?) ?? const [];
      final tasksRaw = (root['tasks'] as List?) ?? const [];
      final warnRaw = (root['warnings'] as List?) ?? const [];

      final schedules = <ScanScheduleCandidate>[];
      for (var i = 0; i < schedRaw.length; i++) {
        final s = schedRaw[i];
        if (s is! Map<String, dynamic>) continue;
        final name = (s['courseName'] as String?)?.trim() ?? '';
        if (name.isEmpty) continue;
        final day = ((s['dayOfWeek'] as num?)?.toInt() ?? 1).clamp(1, 7);
        schedules.add(
          ScanScheduleCandidate(
            id: 'scan_s_$i',
            courseName: name,
            courseCode: (s['courseCode'] as String?)?.trim(),
            dayOfWeek: day,
            startTime: (s['startTime'] as String?)?.trim() ?? '08:00',
            endTime: (s['endTime'] as String?)?.trim() ?? '09:40',
            room: (s['room'] as String?)?.trim(),
            lecturer: (s['lecturer'] as String?)?.trim(),
            sks: (s['sks'] as num?)?.toInt(),
            confidence: (s['confidence'] as num?)?.toDouble() ?? 0.85,
            sourceSnippet: s['sourceSnippet'] as String?,
          ),
        );
      }

      final tasks = <ScanTaskCandidate>[];
      for (var i = 0; i < tasksRaw.length; i++) {
        final t = tasksRaw[i];
        if (t is! Map<String, dynamic>) continue;
        final title = (t['title'] as String?)?.trim() ?? '';
        if (title.isEmpty) continue;
        final prioStr = ((t['priorityHint'] as String?) ?? 'MEDIUM').toUpperCase();
        final prio = prioStr == 'HIGH'
            ? TaskPriority.high
            : prioStr == 'LOW'
                ? TaskPriority.low
                : TaskPriority.medium;
        tasks.add(
          ScanTaskCandidate(
            id: 'scan_t_$i',
            title: title,
            courseName: (t['courseName'] as String?)?.trim(),
            description: (t['description'] as String?)?.trim(),
            deadlineDateIso: (t['deadlineDate'] as String?)?.trim(),
            deadlineTime: (t['deadlineTime'] as String?)?.trim(),
            priority: prio,
            confidence: (t['confidence'] as num?)?.toDouble() ?? 0.85,
            sourceSnippet: t['sourceSnippet'] as String?,
          ),
        );
      }

      return ScanExtractionResult(
        schedules: schedules,
        tasks: tasks,
        warnings: warnRaw.whereType<String>().toList(),
      );
    } catch (_) {
      return null;
    }
  }
}
