/// Android `JobStepReportType.kt`에 대응.
enum JobStepReportType { pass, fail, pending }

/// Android `JobStepReportType.valueOf(dto.registrationResult)`에 대응.
JobStepReportType jobStepReportTypeFromApi(String value) {
  return switch (value) {
    'PASS' => JobStepReportType.pass,
    'FAIL' => JobStepReportType.fail,
    'PENDING' => JobStepReportType.pending,
    _ => throw ArgumentError('Unknown JobStepReportType: $value'),
  };
}
