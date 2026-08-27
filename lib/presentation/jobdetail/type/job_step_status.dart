/// Android `JobStepStatus.kt`에 대응.
enum JobStepStatus { completed, inProgress, upcoming }

/// Android `JobStepStatus.valueOf(dto.status)`에 대응 — 대문자 문자열과
/// 정확히 일치해야 하며, 일치하지 않으면 예외를 던진다.
JobStepStatus jobStepStatusFromApi(String value) {
  return switch (value) {
    'COMPLETED' => JobStepStatus.completed,
    'IN_PROGRESS' => JobStepStatus.inProgress,
    'UPCOMING' => JobStepStatus.upcoming,
    _ => throw ArgumentError('Unknown JobStepStatus: $value'),
  };
}
