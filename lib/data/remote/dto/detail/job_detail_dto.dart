import '../parse_each.dart';

/// Android `JobDetailDto.kt`에 대응.
class JobDetailDto {
  const JobDetailDto({
    required this.companyName,
    required this.postingTitle,
    required this.category,
    required this.location,
    required this.position,
    required this.currentState,
    required this.companyImageUrl,
    required this.summary,
    required this.registrations,
    required this.alarmEnabled,
    this.isScrapped = false,
  });

  factory JobDetailDto.fromJson(Map<String, dynamic> json) {
    return JobDetailDto(
      // 빈 값 하나 때문에 상세 화면 전체가 비지 않게 — 글자는 빈 값으로,
      // 목록은 깨진 항목만 빼고 받는다.
      companyName: json['companyName'] as String? ?? '',
      postingTitle: json['postingTitle'] as String? ?? '',
      category: json['category'] as String? ?? '',
      location: json['location'] as String? ?? '',
      position: json['position'] as String? ?? '',
      currentState: json['currentState'] as String? ?? '',
      companyImageUrl: json['companyImageUrl'] as String? ?? '',
      summary: json['summary'] is Map<String, dynamic>
          ? JobDetailSummaryDto.fromJson(
              json['summary'] as Map<String, dynamic>,
            )
          : const JobDetailSummaryDto(
              registeredCount: 0,
              profileImages: [],
              additionalParticipantCount: 0,
            ),
      registrations: parseEachOrSkip(
        json['registrations'],
        JobDetailRegistrationDto.fromJson,
      ),
      alarmEnabled: json['alarmEnabled'] as bool? ?? false,
      isScrapped: json['isScrapped'] as bool? ?? false,
    );
  }

  final String companyName;
  final String postingTitle;
  final String category;
  final String location;
  final String position;
  final String currentState;
  final String companyImageUrl;
  final JobDetailSummaryDto summary;
  final List<JobDetailRegistrationDto> registrations;
  final bool alarmEnabled;
  final bool isScrapped;
}

class JobDetailSummaryDto {
  const JobDetailSummaryDto({
    required this.registeredCount,
    required this.profileImages,
    required this.additionalParticipantCount,
  });

  factory JobDetailSummaryDto.fromJson(Map<String, dynamic> json) {
    return JobDetailSummaryDto(
      registeredCount: (json['registeredCount'] as num?)?.toInt() ?? 0,
      profileImages: parseEachOrSkip(
        json['profileImages'],
        ParticipantProfileDto.fromJson,
      ),
      additionalParticipantCount:
          (json['additionalParticipantCount'] as num?)?.toInt() ?? 0,
    );
  }

  final int registeredCount;
  final List<ParticipantProfileDto> profileImages;
  final int additionalParticipantCount;
}

class ParticipantProfileDto {
  const ParticipantProfileDto({
    required this.userId,
    required this.profileImageUrl,
  });

  factory ParticipantProfileDto.fromJson(Map<String, dynamic> json) {
    return ParticipantProfileDto(
      userId: (json['userId'] as num?)?.toInt() ?? 0,
      // 이미지가 없으면 기본 프로필을 보여준다.
      profileImageUrl: json['profileImageUrl'] as String? ?? '',
    );
  }

  final int userId;
  final String profileImageUrl;
}

class JobDetailRegistrationDto {
  const JobDetailRegistrationDto({
    required this.registrationId,
    required this.feedCreatedAt,
    required this.nickName,
    required this.registrationResult,
    required this.stage,
  });

  factory JobDetailRegistrationDto.fromJson(Map<String, dynamic> json) {
    return JobDetailRegistrationDto(
      registrationId: json['registrationId'] as int,
      feedCreatedAt: json['feedCreatedAt'] as String,
      nickName: json['nickName'] as String? ?? '',
      registrationResult: json['registrationResult'] as String,
      stage: json['stage'] as String? ?? '',
    );
  }

  final int registrationId;
  final String feedCreatedAt;
  final String nickName;
  final String registrationResult;
  final String stage;
}
