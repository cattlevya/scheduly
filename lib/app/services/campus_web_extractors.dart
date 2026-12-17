import 'dart:convert';
import '../models/campus_sync_models.dart';
import '../models/enums.dart';

class CampusWebExtractors {
  CampusWebExtractors._();

  static const String teraversaExtractorJs = r'''
    (async function() {
      const payload = { source: "teraversa", sessionExpired: false, courses: [], tasks: [], profile: {} };
      try {
        const isAuth = !!(document.body && document.body.classList.contains('unsoed-auth'));
        const hasAuthCard = !!document.querySelector('.auth-btn-civitas, a[href*="/auth/unsoed/redirect"]');
        const path = (location.pathname || '').toLowerCase();
        if (isAuth || hasAuthCard || path.indexOf('/login') >= 0 || path === '/') {
          payload.sessionExpired = true;
          if (window.SchedulyyBridge) window.SchedulyyBridge.postMessage(JSON.stringify(payload));
          return;
        }

        const b = document.querySelector('.header .user-info .user-details h4 b');
        if (b && b.innerText) payload.profile.name = b.innerText.trim();

        const nimEl = document.querySelector('.homemhs-greeting-meta span');
        if (nimEl && nimEl.innerText) payload.profile.nim = nimEl.innerText.trim().toUpperCase();

        const ktm = document.querySelector('#card-ktm');
        const ktmText = ktm ? (ktm.textContent || '').replace(/\s+/g, ' ').trim() : '';
        if (!payload.profile.nim && ktmText) {
          const nm = ktmText.match(/\b[A-Z]\d[A-Z]\d{6}\b/i);
          if (nm) payload.profile.nim = nm[0].toUpperCase();
        }
        const prodiMatch = ktmText.match(/\b((?:S[123]|D[34])\s+[A-Za-z][A-Za-z\s]{2,36})(?=\s+(?:FAKULTAS|UNIVERSITAS|$|\d|[A-Z]{2,}))/i)
          || ktmText.match(/\b((?:S[123]|D[34])\s+[A-Za-z]+(?:\s+[A-Za-z]+)?)\b/);
        if (prodiMatch) payload.profile.major = prodiMatch[1].trim();
        const emailMatch = ktmText.match(/[a-zA-Z0-9._%+-]+@(?:mhs\.)?unsoed\.ac\.id/i);
        if (emailMatch) payload.profile.email = emailMatch[0];

        const fetchDoc = async function(targetPath) {
          try {
            const r = await fetch(targetPath, { credentials: 'include' });
            if (!r.ok || r.url.indexOf('/login') >= 0) return null;
            const html = await r.text();
            const doc = new DOMParser().parseFromString(html, 'text/html');
            if (doc.body && doc.body.classList.contains('unsoed-auth')) return null;
            return doc;
          } catch (e) {
            return null;
          }
        };

        const docs = await Promise.all([
          fetchDoc('/mobile/jadwal'),
          fetchDoc('/mobile/riwayatkhs'),
          fetchDoc('/mobile/riwayatipk')
        ]);

        const docJadwal = docs[0];
        const docKhs = docs[1];
        const docIpk = docs[2];

        if (docJadwal) {
          const seen = {};
          docJadwal.querySelectorAll('section.jadwal-mhs__day').forEach(function(sec) {
            let dayLabel = sec.getAttribute('aria-label') || '';
            const h2 = sec.querySelector('.jadwal-mhs__day-head h2');
            if (h2 && h2.innerText) dayLabel = h2.innerText.trim();

            sec.querySelectorAll('li.jadwal-mhs__item').forEach(function(li) {
              const inp = li.querySelector('input[data-teranotif-kuliah], input.form-check-input');
              const kodeEl = li.querySelector('.jadwal-mhs__kode');
              const kelasEl = li.querySelector('.jadwal-mhs__kelas');
              const titleEl = li.querySelector('.jadwal-mhs__item-title');
              const pillsText = Array.from(li.querySelectorAll('.jadwal-mhs__pills span, .jadwal-mhs__pills div, .jadwal-mhs__pills')).map(function(p) {
                return (p.textContent || '').replace(/\s+/g, ' ').trim();
              }).join(' | ');

              let nama = inp ? (inp.getAttribute('data-nama') || '') : '';
              if (!nama && titleEl) {
                const clone = titleEl.cloneNode(true);
                clone.querySelectorAll('.jadwal-mhs__kode, .jadwal-mhs__kelas').forEach(function(el) { el.remove(); });
                nama = (clone.textContent || '').replace(/\s+/g, ' ').trim();
              }
              if (!nama) return;

              const hari = (inp ? inp.getAttribute('data-hari') : '') || dayLabel;
              const rawJam = (inp ? inp.getAttribute('data-jam') : '') || '';
              const timeRx = /(\d{1,2}[:.]\d{2})(?:[:.]\d{2})?\s*[-–]\s*(\d{1,2}[:.]\d{2})(?:[:.]\d{2})?/;
              const jamMatch = rawJam.match(timeRx) || pillsText.match(timeRx);
              const kode = (inp ? inp.getAttribute('data-kodekul') : '') || (kodeEl ? kodeEl.textContent.trim() : '');
              const kelas = (inp ? inp.getAttribute('data-idkelas') : '') || (kelasEl ? kelasEl.textContent.trim() : '');
              let ruang = inp ? (inp.getAttribute('data-ruang') || '') : '';
              if (!ruang) {
                const rm = pillsText.match(/Ruang\s+([^|]+)/i);
                if (rm) ruang = rm[1].trim();
              }
              const sksMatch = pillsText.match(/(\d+)\s*SKS/i);
              const startTime = jamMatch ? jamMatch[1].replace('.', ':') : null;
              const endTime = jamMatch ? jamMatch[2].replace('.', ':') : null;
              const dedup = [kode, kelas, hari, startTime, endTime, nama].join('|');
              if (seen[dedup]) return;
              seen[dedup] = true;

              payload.courses.push({
                name: nama,
                code: kode || null,
                classGroup: kelas || null,
                dayName: hari || null,
                startTime: startTime,
                endTime: endTime,
                room: ruang || null,
                sks: sksMatch ? parseInt(sksMatch[1], 10) : 2
              });
            });
          });
        }

        const termCodes = [];
        if (docIpk) {
          docIpk.querySelectorAll('table tbody tr').forEach(function(tr) {
            const td = tr.querySelector('td');
            const txt = td ? (td.textContent || '') : '';
            const m = txt.match(/(\d{6,9})/);
            if (m && termCodes.indexOf(m[1]) < 0) termCodes.push(m[1]);
          });
        }
        if (docKhs) {
          docKhs.querySelectorAll('button[onclick*="showKHS"]').forEach(function(btn) {
            const oc = btn.getAttribute('onclick') || '';
            const m = oc.match(/showKHS\(['"]?(\d{6,9})['"]?\)/);
            if (m && termCodes.indexOf(m[1]) < 0) termCodes.push(m[1]);
          });
        }
        termCodes.sort();
        if (termCodes.length > 0) {
          payload.profile.semester = String(termCodes.length);
          const latestTerm = termCodes[termCodes.length - 1];
          try {
            const kr = await fetch('/mobile/khs/' + latestTerm, { credentials: 'include' });
            if (kr.ok) {
              const kj = await kr.json();
              if (kj && Array.isArray(kj.data) && kj.data.length > 0) {
                const it0 = kj.data[0];
                if (it0.namamhs && !payload.profile.name) payload.profile.name = String(it0.namamhs).trim();
                if (it0.nim && !payload.profile.nim) payload.profile.nim = String(it0.nim).trim().toUpperCase();
                if (it0.namaprogstudi) payload.profile.major = String(it0.namaprogstudi).trim();
                const parsedSem = parseInt(it0.semester || '0', 10);
                if (parsedSem > 0) payload.profile.semester = String(parsedSem);
              }
            }
          } catch (e) {}
        }
      } catch (e) {
        payload.error = String(e);
      }
      if (window.SchedulyyBridge) {
        window.SchedulyyBridge.postMessage(JSON.stringify(payload));
      }
    })();
  ''';

  static const String eldiruExtractorJs = r'''
    (async function() {
      const payload = { source: "eldiru", sessionExpired: false, courses: [], tasks: [], profile: {} };
      try {
        const host = (location.hostname || '').toLowerCase();
        const path = (location.pathname || '').toLowerCase();
        if (host.indexOf('kori.unsoed.ac.id') >= 0 || path.indexOf('/login') === 0) {
          payload.sessionExpired = true;
          if (window.SchedulyyBridge) window.SchedulyyBridge.postMessage(JSON.stringify(payload));
          return;
        }

        const userEl = document.querySelector('.usertext, .usermenu .userbutton, .usermenu .userfullname, .logininfo a');
        if (userEl && userEl.textContent) {
          payload.profile.name = userEl.textContent.trim();
        }

        if (window.M && M.cfg && M.cfg.sesskey) {
          const sesskey = encodeURIComponent(M.cfg.sesskey);
          const nowSec = Math.floor(Date.now() / 1000) - 86400;
          const body = JSON.stringify([
            {
              index: 0,
              methodname: 'core_course_get_enrolled_courses_by_timeline_classification',
              args: { offset: 0, limit: 24, classification: 'inprogress', sort: 'fullname' }
            },
            {
              index: 1,
              methodname: 'core_calendar_get_action_events_by_timesort',
              args: { limitnum: 40, timesortfrom: nowSec }
            }
          ]);
          const res = await fetch('/lib/ajax/service.php?sesskey=' + sesskey, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: body,
            credentials: 'same-origin'
          });
          if (res.ok) {
            const data = await res.json();
            if (Array.isArray(data)) {
              const cBlock = data[0];
              const eBlock = data[1];
              const errMsg = String((cBlock && cBlock.exception && cBlock.exception.errorcode) || (eBlock && eBlock.exception && eBlock.exception.errorcode) || '');
              if ((cBlock && cBlock.error && /login|sesskey/i.test(errMsg)) || (eBlock && eBlock.error && /login|sesskey/i.test(errMsg))) {
                payload.sessionExpired = true;
                if (window.SchedulyyBridge) window.SchedulyyBridge.postMessage(JSON.stringify(payload));
                return;
              }
              const rawCourses = (cBlock && !cBlock.error && cBlock.data && Array.isArray(cBlock.data.courses))
                ? cBlock.data.courses
                : ((cBlock && !cBlock.error && Array.isArray(cBlock.data)) ? cBlock.data : []);
              rawCourses.forEach(function(c) {
                const name = c.fullname || c.shortname;
                if (name) {
                  payload.courses.push({ name: String(name).trim(), code: c.shortname || null });
                }
              });

              if (eBlock && !eBlock.error && eBlock.data && Array.isArray(eBlock.data.events)) {
                eBlock.data.events.forEach(function(ev) {
                  if (ev.name) {
                    const desc = (ev.description || '')
                      .replace(/<[^>]+>/g, ' ')
                      .replace(/\s+/g, ' ')
                      .trim();
                    payload.tasks.push({
                      title: String(ev.name).trim(),
                      course: (ev.course && (ev.course.fullname || ev.course.shortname)) || null,
                      timesort: ev.timesort || null,
                      notes: desc ? desc.slice(0, 180) : null
                    });
                  }
                });
              }
            }
          }
        } else {
          payload.sessionExpired = true;
        }

        if (payload.courses.length === 0) {
          document.querySelectorAll('a[href*="/course/view.php?id="], .coursename, [data-region="course-content"] .multiline').forEach(function(el) {
            const txt = (el.textContent || '').replace(/\s+/g, ' ').trim();
            if (txt.length >= 3 && !payload.courses.some(function(x) { return x.name === txt; })) {
              payload.courses.push({ name: txt, code: null });
            }
          });
        }

        if (payload.tasks.length === 0) {
          document.querySelectorAll('[data-region="event-list-item"], .calendar_event_course, .eventlist .event').forEach(function(el) {
            const titleEl = el.querySelector('.event-name, h6, h3, a');
            const title = titleEl ? (titleEl.textContent || '').trim() : '';
            if (title.length >= 3) {
              payload.tasks.push({ title: title, course: null, timesort: null });
            }
          });
        }
      } catch (e) {
        payload.error = String(e);
      }
      if (window.SchedulyyBridge) {
        window.SchedulyyBridge.postMessage(JSON.stringify(payload));
      }
    })();
  ''';

  static const String siaTableExtractorJs = r'''
    (function() {
      const payload = { source: "sia", sessionExpired: false, courses: [], tasks: [], profile: {} };
      try {
        const bodyText = document.body ? document.body.innerText : '';
        const nimMatch = bodyText.match(/(?:NIM|NPM)\s*[:\t ]\s*([A-Z0-9]{6,16})/i);
        if (nimMatch) payload.profile.nim = nimMatch[1].trim();
        const namaMatch = bodyText.match(/Nama\s*[:\t ]\s*([^\n\r]{3,48})/i);
        if (namaMatch) payload.profile.name = namaMatch[1].trim();
        const prodiMatch = bodyText.match(/(?:Program Studi|Prodi|Jurusan)\s*[:\t ]\s*([^\n\r]{3,48})/i);
        if (prodiMatch) payload.profile.major = prodiMatch[1].trim();

        const dayRegex = /\b(senin|selasa|rabu|kamis|jumat|jum'at|sabtu|minggu)\b/i;
        const timeRegex = /(\d{1,2}[:.]\d{2})\s*(?:[-–—]|s\/?d)\s*(\d{1,2}[:.]\d{2})/i;
        const codeRegex = /\b[A-Z]{2,5}[- ]?\d{3,5}\b/;

        document.querySelectorAll('table tr').forEach(function(tr) {
          const cells = Array.from(tr.querySelectorAll('td, th')).map(function(c) {
            return (c.innerText || '').replace(/\s+/g, ' ').trim();
          }).filter(Boolean);
          if (cells.length < 2) return;

          const rowStr = cells.join(' | ');
          const dMatch = rowStr.match(dayRegex);
          const tMatch = rowStr.match(timeRegex);
          if (!dMatch && !tMatch) return;

          let courseName = '';
          let code = null;
          let room = null;
          let sks = null;

          cells.forEach(function(cell) {
            if (!code && codeRegex.test(cell) && cell.length <= 16) {
              code = cell;
            } else if (!sks && /^[1-6]$/.test(cell)) {
              sks = parseInt(cell, 10);
            } else if (!room && /^(?:R\.|Ruang|Lab|Gedung)/i.test(cell)) {
              room = cell;
            } else if (!dayRegex.test(cell) && !timeRegex.test(cell) && cell.length > courseName.length && cell.length >= 4 && !/^\d+$/.test(cell)) {
              courseName = cell;
            }
          });

          if (courseName) {
            payload.courses.push({
              name: courseName,
              code: code,
              dayName: dMatch ? dMatch[1] : null,
              startTime: tMatch ? tMatch[1].replace('.', ':') : null,
              endTime: tMatch ? tMatch[2].replace('.', ':') : null,
              room: room,
              sks: sks
            });
          }
        });
      } catch (e) {
        payload.error = String(e);
      }
      if (window.SchedulyyBridge) {
        window.SchedulyyBridge.postMessage(JSON.stringify(payload));
      }
    })();
  ''';

  static bool isEldiruLoginRedirectUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    final host = uri.host.toLowerCase();
    final path = uri.path.toLowerCase();
    return host == 'kori.unsoed.ac.id' ||
        (host == 'eldiru.unsoed.ac.id' && path.startsWith('/login'));
  }

  static bool isEldiruAuthenticatedUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    final host = uri.host.toLowerCase();
    final path = uri.path.toLowerCase();
    return host == 'eldiru.unsoed.ac.id' && !path.startsWith('/login');
  }

  static bool isTeraversaHomeUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    final host = uri.host.toLowerCase();
    final path = uri.path.toLowerCase();
    return host == 'teraversa.unsoed.ac.id' &&
        path.isNotEmpty &&
        path != '/' &&
        !path.startsWith('/login') &&
        !path.startsWith('/auth/');
  }

  static bool isInvalidDisplayName(String raw) {
    final trimmed = raw.trim();
    if (trimmed.length < 3) return true;
    if (RegExp(r'^\d+$').hasMatch(trimmed)) return true;
    final lower = trimmed.toLowerCase();
    if (['@', '(', ')', '.com', '.id', 'http', '/'].any(lower.contains)) return true;
    const blocked = [
      '404', '403', '500', 'not found', 'forbidden', 'error', 'login', 'masuk',
      'unsoed account', 'dashboard', 'selamat datang', 'mahasiswa unsoed',
      'contoh', 'teraversa', 'good morning', 'good afternoon', 'good evening',
    ];
    return blocked.any((b) => lower == b || (lower.contains(b) && trimmed.length <= 28));
  }

  static String cleanDisplayName(String raw) {
    final collapsed = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (collapsed.isEmpty || isInvalidDisplayName(collapsed)) return '';
    return collapsed.split(' ').map((part) {
      if (part == part.toUpperCase() && part.length > 2) {
        return part[0].toUpperCase() + part.substring(1).toLowerCase();
      }
      return part;
    }).join(' ');
  }

  static String? displayNameFromUnsoedEmail(String email) {
    final lower = email.trim().toLowerCase();
    if (!lower.contains('@unsoed.ac.id') && !lower.contains('@mhs.unsoed.ac.id')) {
      return null;
    }
    final prefix = lower.split('@').first;
    final parts = prefix
        .split(RegExp(r'[._-]'))
        .where((p) => RegExp(r'[a-zA-Z]').hasMatch(p))
        .toList();
    if (parts.isEmpty) return null;
    final formatted =
        parts.map((p) => p[0].toUpperCase() + p.substring(1)).join(' ');
    return isInvalidDisplayName(formatted) ? null : formatted;
  }

  static CampusSyncBundle parseWebExtractionJson(
    CampusPortal portal,
    String rawJson, {
    int? nowEpochMs,
  }) {
    final now = nowEpochMs ?? DateTime.now().millisecondsSinceEpoch;
    final root = jsonDecode(rawJson) as Map<String, dynamic>;
    if (root['sessionExpired'] == true) {
      return CampusSyncBundle(portal: portal, sessionExpired: true);
    }

    final profileMap = root['profile'] as Map<String, dynamic>?;
    SyncedProfileCandidate? profile;
    if (profileMap != null) {
      final email = (profileMap['email'] as String?)?.trim();
      final cleaned = cleanDisplayName((profileMap['name'] as String?) ?? '');
      final name = cleaned.isNotEmpty
          ? cleaned
          : (email != null && email.isNotEmpty ? displayNameFromUnsoedEmail(email) : null);
      final nim = (profileMap['nim'] as String?)?.trim().toUpperCase();
      final major = (profileMap['major'] as String?)?.trim();
      final semester = (profileMap['semester'] as String?)?.trim();

      if ((name != null && name.isNotEmpty) ||
          (nim != null && nim.isNotEmpty) ||
          (major != null && major.isNotEmpty) ||
          (semester != null && semester.isNotEmpty)) {
        profile = SyncedProfileCandidate(
          name: (name != null && name.isNotEmpty) ? name : null,
          nim: (nim != null && nim.isNotEmpty) ? nim : null,
          major: (major != null && major.isNotEmpty) ? major : null,
          semester: (semester != null && semester.isNotEmpty) ? semester : null,
        );
      }
    }

    final coursesList = (root['courses'] as List?) ?? const [];
    final courses = <SyncedCourseCandidate>[];
    for (var i = 0; i < coursesList.length; i++) {
      final item = coursesList[i];
      if (item is! Map<String, dynamic>) continue;
      final name = (item['name'] as String?)?.trim() ?? '';
      if (name.isEmpty) continue;
      courses.add(
        SyncedCourseCandidate(
          id: 'web_c_$i',
          name: name,
          code: _nonEmpty(item['code'] as String?),
          classGroup: _nonEmpty(item['classGroup'] as String?),
          dayOfWeek: mapIndonesianDayToInt(item['dayName'] as String?),
          startTime: normalizeClock(item['startTime'] as String?),
          endTime: normalizeClock(item['endTime'] as String?),
          room: _nonEmpty(item['room'] as String?),
          lecturer: _nonEmpty(item['lecturer'] as String?),
          sks: (item['sks'] as num?)?.toInt(),
        ),
      );
    }

    final tasksList = (root['tasks'] as List?) ?? const [];
    final tasks = <SyncedTaskCandidate>[];
    const urgentThresholdMs = 48 * 3600 * 1000;
    for (var i = 0; i < tasksList.length; i++) {
      final item = tasksList[i];
      if (item is! Map<String, dynamic>) continue;
      final title = (item['title'] as String?)?.trim() ?? '';
      if (title.isEmpty) continue;
      final timesort = (item['timesort'] as num?)?.toInt();
      final deadlineMs = timesort != null ? timesort * 1000 : null;
      final urgent = deadlineMs != null &&
          (deadlineMs - now) >= 0 &&
          (deadlineMs - now) <= urgentThresholdMs;
      tasks.add(
        SyncedTaskCandidate(
          id: 'web_t_$i',
          title: title,
          courseName: _nonEmpty(item['course'] as String?),
          deadlineEpochMs: deadlineMs,
          notes: _nonEmpty(item['notes'] as String?),
          priority: urgent ? TaskPriority.high : TaskPriority.medium,
        ),
      );
    }

    return CampusSyncBundle(
      portal: portal,
      sessionExpired: false,
      profile: profile,
      courses: courses,
      tasks: tasks,
    );
  }

  static String? _nonEmpty(String? v) {
    final t = v?.trim();
    return (t == null || t.isEmpty) ? null : t;
  }

  static int? mapIndonesianDayToInt(String? dayName) {
    final clean = dayName?.toLowerCase().trim();
    if (clean == null || clean.isEmpty) return null;
    if (clean.startsWith('sen') || clean.startsWith('mon')) return 1;
    if (clean.startsWith('sel') || clean.startsWith('tue')) return 2;
    if (clean.startsWith('rab') || clean.startsWith('wed')) return 3;
    if (clean.startsWith('kam') || clean.startsWith('thu')) return 4;
    if (clean.startsWith('jum') || clean.startsWith('fri')) return 5;
    if (clean.startsWith('sab') || clean.startsWith('sat')) return 6;
    if (clean.startsWith('min') || clean.startsWith('sun')) return 7;
    return null;
  }

  static String? normalizeClock(String? raw) {
    final clean = raw?.trim().replaceAll('.', ':');
    if (clean == null || clean.isEmpty) return null;
    final parts = clean.split(':');
    if (parts.length < 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) return null;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
  }
}
