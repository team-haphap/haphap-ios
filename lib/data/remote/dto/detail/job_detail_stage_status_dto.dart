/// Android `JobDetailStageStatusDto.kt`에 대응.
///
/// `defaultSelectedStageId`는 API 응답엔 있지만 Android 매퍼도 쓰지 않는
/// 필드라(`selectedTab`은 항상 0으로 시작) 동일하게 파싱만 하고 무시한다.
class JobDetailStageStatusListDto {
  const JobDetailStageStatusListDto({
    required this.stages,
    required this.defaultSelectedStageId,
  });

  factory JobDetailStageStatusListDto.fromJson(Map<String, dynamic> json) {
    return JobDetailStageStatusListDto(
      stages: (json['stages'] as List)
          .map(
            (e) => JobDetailStageStatusDto.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      defaultSelectedStageId: json['defaultSelectedStageId'] as int,
    );
  }

  final List<JobDetailStageStatusDto> stages;
  final int defaultSelectedStageId;
}

class JobDetailStageStatusDto {
  const JobDetailStageStatusDto({
    required this.stageId,
    required this.orderIndex,
    required this.stageName,
    required this.status,
  });

  factory JobDetailStageStatusDto.fromJson(Map<String, dynamic> json) {
    return JobDetailStageStatusDto(
      stageId: json['stageId'] as int,
      orderIndex: json['orderIndex'] as int,
      stageName: json['stageName'] as String,
      status: json['status'] as String,
    );
  }

  final int stageId;
  final int orderIndex;
  final String stageName;
  final String status;
}
