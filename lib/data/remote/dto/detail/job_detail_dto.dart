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
  });

  factory JobDetailDto.fromJson(Map<String, dynamic> json) {
    return JobDetailDto(
      companyName: json['companyName'] as String,
      postingTitle: json['postingTitle'] as String,
      category: json['category'] as String,
      location: json['location'] as String,
      position: json['position'] as String,
      currentState: json['currentState'] as String,
      companyImageUrl: json['companyImageUrl'] as String,
      summary: JobDetailSummaryDto.fromJson(
        json['summary'] as Map<String, dynamic>,
      ),
      registrations: (json['registrations'] as List)
          .map(
            (e) => JobDetailRegistrationDto.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      alarmEnabled: json['alarmEnabled'] as bool,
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
}

class JobDetailSummaryDto {
  const JobDetailSummaryDto({
    required this.registeredCount,
    required this.profileImages,
    required this.additionalParticipantCount,
  });

  factory JobDetailSummaryDto.fromJson(Map<String, dynamic> json) {
    return JobDetailSummaryDto(
      registeredCount: json['registeredCount'] as int,
      profileImages: (json['profileImages'] as List)
          .map((e) => ParticipantProfileDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      additionalParticipantCount: json['additionalParticipantCount'] as int,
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
      userId: json['userId'] as int,
      profileImageUrl: json['profileImageUrl'] as String,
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
      nickName: json['nickName'] as String,
      registrationResult: json['registrationResult'] as String,
      stage: json['stage'] as String,
    );
  }

  final int registrationId;
  final String feedCreatedAt;
  final String nickName;
  final String registrationResult;
  final String stage;
}
