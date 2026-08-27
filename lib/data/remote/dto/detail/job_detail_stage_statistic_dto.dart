/// Android `JobDetailStageStatisticDto.kt`에 대응.
class JobDetailStageStatisticDto {
  const JobDetailStageStatisticDto({
    required this.stageId,
    required this.passCount,
    required this.failCount,
    required this.pendingCount,
  });

  factory JobDetailStageStatisticDto.fromJson(Map<String, dynamic> json) {
    return JobDetailStageStatisticDto(
      stageId: json['stageId'] as int,
      passCount: json['passCount'] as int,
      failCount: json['failCount'] as int,
      pendingCount: json['pendingCount'] as int,
    );
  }

  final int stageId;
  final int passCount;
  final int failCount;
  final int pendingCount;
}
