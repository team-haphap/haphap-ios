import '../parse_each.dart';

/// Android `JobDetailStageDto.kt`에 대응.
class JobDetailStageListDto {
  const JobDetailStageListDto({required this.postingId, required this.stages});

  factory JobDetailStageListDto.fromJson(Map<String, dynamic> json) {
    return JobDetailStageListDto(
      postingId: (json['postingId'] as num?)?.toInt() ?? 0,
      stages: parseEachOrSkip(json['stages'], JobDetailStageDto.fromJson),
    );
  }

  final int postingId;
  final List<JobDetailStageDto> stages;
}

class JobDetailStageDto {
  const JobDetailStageDto({
    required this.stageId,
    required this.stageName,
    required this.orderIndex,
  });

  factory JobDetailStageDto.fromJson(Map<String, dynamic> json) {
    return JobDetailStageDto(
      stageId: json['stageId'] as int,
      stageName: json['stageName'] as String,
      orderIndex: json['orderIndex'] as int,
    );
  }

  final int stageId;
  final String stageName;
  final int orderIndex;
}
