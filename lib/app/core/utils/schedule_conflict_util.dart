import '../../models/entities.dart';

class ScheduleConflictUtil {
  ScheduleConflictUtil._();

  static List<ClassSessionUiModel> calculateConflicts(
    List<ClassSessionUiModel> sessions,
  ) {
    if (sessions.isEmpty) return const [];

    final byDay = <int, List<ClassSessionUiModel>>{};
    for (final s in sessions) {
      byDay.putIfAbsent(s.dayOfWeek, () => []).add(s);
    }

    final result = <ClassSessionUiModel>[];

    for (final daySessions in byDay.values) {
      final sorted = [...daySessions]
        ..sort((a, b) {
          final cmp = a.startMinutes.compareTo(b.startMinutes);
          return cmp != 0 ? cmp : a.endMinutes.compareTo(b.endMinutes);
        });

      final clusters = <List<ClassSessionUiModel>>[];
      var currentCluster = <ClassSessionUiModel>[];
      var clusterEnd = -1;

      for (final session in sorted) {
        if (currentCluster.isEmpty) {
          currentCluster.add(session);
          clusterEnd = session.endMinutes;
        } else if (session.startMinutes < clusterEnd) {
          currentCluster.add(session);
          if (session.endMinutes > clusterEnd) {
            clusterEnd = session.endMinutes;
          }
        } else {
          clusters.add(currentCluster);
          currentCluster = [session];
          clusterEnd = session.endMinutes;
        }
      }
      if (currentCluster.isNotEmpty) {
        clusters.add(currentCluster);
      }

      for (final cluster in clusters) {
        final tracks = <List<ClassSessionUiModel>>[];
        for (final session in cluster) {
          var placed = false;
          for (final track in tracks) {
            final lastEnd = track.last.endMinutes;
            if (session.startMinutes >= lastEnd) {
              track.add(session);
              placed = true;
              break;
            }
          }
          if (!placed) {
            tracks.add([session]);
          }
        }

        final totalTracks = tracks.length;
        final hasActualOverlap = totalTracks > 1;
        for (var trackIdx = 0; trackIdx < tracks.length; trackIdx++) {
          for (final s in tracks[trackIdx]) {
            result.add(
              s.copyWith(
                conflictIndex: trackIdx,
                totalConflicts: hasActualOverlap ? totalTracks : 1,
              ),
            );
          }
        }
      }
    }

    result.sort((a, b) {
      final d = a.dayOfWeek.compareTo(b.dayOfWeek);
      if (d != 0) return d;
      final t = a.startMinutes.compareTo(b.startMinutes);
      if (t != 0) return t;
      return a.conflictIndex.compareTo(b.conflictIndex);
    });

    return result;
  }
}
