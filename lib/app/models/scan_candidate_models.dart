import 'enums.dart';

class ScanScheduleCandidate {
  final String id;
  final String courseName;
  final String? courseCode;
  final int dayOfWeek;
  final String startTime;
  final String endTime;
  final String? room;
  final String? lecturer;
  final int? sks;
  final double confidence;
  final String? sourceSnippet;
  final bool isDuplicate;
  final String? duplicateWarning;
  final bool isSelected;

  const ScanScheduleCandidate({
    required this.id,
    required this.courseName,
    this.courseCode,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    this.room,
    this.lecturer,
    this.sks,
    this.confidence = 0.85,
    this.sourceSnippet,
    this.isDuplicate = false,
    this.duplicateWarning,
    this.isSelected = true,
  });

  ScanScheduleCandidate copyWith({
    bool? isDuplicate,
    String? duplicateWarning,
    bool? isSelected,
  }) =>
      ScanScheduleCandidate(
        id: id,
        courseName: courseName,
        courseCode: courseCode,
        dayOfWeek: dayOfWeek,
        startTime: startTime,
        endTime: endTime,
        room: room,
        lecturer: lecturer,
        sks: sks,
        confidence: confidence,
        sourceSnippet: sourceSnippet,
        isDuplicate: isDuplicate ?? this.isDuplicate,
        duplicateWarning: duplicateWarning ?? this.duplicateWarning,
        isSelected: isSelected ?? this.isSelected,
      );
}

class ScanTaskCandidate {
  final String id;
  final String title;
  final String? courseName;
  final String? description;
  final String? deadlineDateIso;
  final String? deadlineTime;
  final TaskPriority priority;
  final double confidence;
  final String? sourceSnippet;
  final bool isDuplicate;
  final String? duplicateWarning;
  final bool isSelected;

  const ScanTaskCandidate({
    required this.id,
    required this.title,
    this.courseName,
    this.description,
    this.deadlineDateIso,
    this.deadlineTime,
    this.priority = TaskPriority.medium,
    this.confidence = 0.85,
    this.sourceSnippet,
    this.isDuplicate = false,
    this.duplicateWarning,
    this.isSelected = true,
  });

  ScanTaskCandidate copyWith({
    bool? isDuplicate,
    String? duplicateWarning,
    bool? isSelected,
  }) =>
      ScanTaskCandidate(
        id: id,
        title: title,
        courseName: courseName,
        description: description,
        deadlineDateIso: deadlineDateIso,
        deadlineTime: deadlineTime,
        priority: priority,
        confidence: confidence,
        sourceSnippet: sourceSnippet,
        isDuplicate: isDuplicate ?? this.isDuplicate,
        duplicateWarning: duplicateWarning ?? this.duplicateWarning,
        isSelected: isSelected ?? this.isSelected,
      );
}

class ScanExtractionResult {
  final List<ScanScheduleCandidate> schedules;
  final List<ScanTaskCandidate> tasks;
  final List<String> warnings;

  const ScanExtractionResult({
    this.schedules = const [],
    this.tasks = const [],
    this.warnings = const [],
  });
}
