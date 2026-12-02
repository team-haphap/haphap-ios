import '../parse_each.dart';

/// Android `JobDetailStageStatusDto.kt`에 대응.
///
/// `defaultSelectedStageId`: 처음 선택할 전형(화면설계서 — 디폴트는 현재
/// 진행 중인 전형, 아직 시작 전이면 첫 번째 전형). 없으면 null.
class JobDetailStageStatusListDto {
  const JobDetailStageStatusListDto({
    required this.stages,
    required this.defaultSelectedStageId,
  });

  factory JobDetailStageStatusListDto.fromJson(Map<String, dynamic> json) {
    return JobDetailStageStatusListDto(
      stages: parseEachOrSkip(json['stages'], JobDetailStageStatusDto.fromJson),
      defaultSelectedStageId: (json['defaultSelectedStageId'] as num?)?.toInt(),
    );
  }

  final List<JobDetailStageStatusDto> stages;
  final int? defaultSelectedStageId;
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
