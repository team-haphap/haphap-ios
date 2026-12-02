import '../json_read.dart';

/// `GET /api/v1/my-page` 응답. Android `MyPageSummaryResponseDto.kt`에 대응.
class MyPageSummaryResponseDto {
  const MyPageSummaryResponseDto({
    required this.nickname,
    required this.profileImageUrl,
    required this.point,
    required this.rejectedCount,
    required this.approvedCount,
    required this.hasUpcomingAnnouncement,
    required this.recentPassCardIds,
  });

  factory MyPageSummaryResponseDto.fromJson(Map<String, dynamic> json) {
    final member = readObject(json['member']);
    final certification = readObject(json['passCertification']);
    return MyPageSummaryResponseDto(
      nickname: readString(member['nickname']),
      profileImageUrl: readNullableString(member['profileImageUrl']),
      point: readInt(member['point']),
      rejectedCount: readInt(certification['rejectedCount']),
      approvedCount: readInt(certification['approvedCount']),
      hasUpcomingAnnouncement: readBool(json['hasUpcomingAnnouncement']),
      recentPassCardIds: readIntList(json['recentPassCardIds']),
    );
  }

  final String nickname;

  /// 프로필 이미지가 없으면 null.
  final String? profileImageUrl;
  final int point;
  final int rejectedCount;
  final int approvedCount;
  final bool hasUpcomingAnnouncement;

  /// 최근 7일 이내 승인된 합격카드 id (승인 최신순).
  final List<int> recentPassCardIds;
}

/// `GET /api/v1/my-page/registrations/preview` 응답 항목.
class MyRegistrationPreviewDto {
  const MyRegistrationPreviewDto({
    required this.postingId,
    required this.title,
    required this.currentState,
    required this.applicantCount,
    required this.logoImageUrl,
    required this.appliedAt,
  });

  factory MyRegistrationPreviewDto.fromJson(Map<String, dynamic> json) {
    return MyRegistrationPreviewDto(
      postingId: readInt(json['postingId']),
      title: readString(json['title']),
      currentState: readString(json['currentState']),
      applicantCount: readInt(json['applicantCount']),
      logoImageUrl: readString(json['logoImageUrl']),
      appliedAt: readString(json['appliedAt']),
    );
  }

  static List<MyRegistrationPreviewDto> listFromJson(
    Map<String, dynamic> json,
  ) => readObjectList(
    json['registrations'],
  ).map(MyRegistrationPreviewDto.fromJson).toList();

  final int postingId;
  final String title;
  final String currentState;
  final int applicantCount;
  final String logoImageUrl;
  final String appliedAt;
}

/// `GET /api/v1/my-page/registrations` 응답.
class MyApplicationResponseDto {
  const MyApplicationResponseDto({
    required this.inProgressCount,
    required this.allClosedCount,
    required this.registrations,
  });

  factory MyApplicationResponseDto.fromJson(Map<String, dynamic> json) {
    final counts = readObject(json['counts']);
    return MyApplicationResponseDto(
      inProgressCount: readInt(counts['inProgressCount']),
      allClosedCount: readInt(counts['allClosedCount']),
      registrations: readObjectList(
        json['registrations'],
      ).map(MyApplicationDto.fromJson).toList(),
    );
  }

  final int inProgressCount;
  final int allClosedCount;
  final List<MyApplicationDto> registrations;
}

class MyApplicationDto {
  const MyApplicationDto({
    required this.postingId,
    required this.companyName,
    required this.title,
    required this.logoImageUrl,
    required this.currentState,
    required this.myResult,
  });

  factory MyApplicationDto.fromJson(Map<String, dynamic> json) {
    return MyApplicationDto(
      postingId: readInt(json['postingId']),
      companyName: readString(json['companyName']),
      title: readString(json['title']),
      logoImageUrl: readString(json['logoImageUrl']),
      currentState: readNullableString(json['currentState']),
      myResult: readString(json['myResult']),
    );
  }

  final int postingId;
  final String companyName;
  final String title;
  final String logoImageUrl;
  final String? currentState;
  final String myResult;
}

/// `PATCH /api/v1/members/me` 응답 중 화면에 필요한 값.
class MemberProfileResponseDto {
  const MemberProfileResponseDto({
    required this.nickname,
    required this.profileImageUrl,
  });

  factory MemberProfileResponseDto.fromJson(Map<String, dynamic> json) {
    return MemberProfileResponseDto(
      nickname: readString(json['nickname']),
      profileImageUrl: readNullableString(json['profileImageUrl']),
    );
  }

  final String nickname;
  final String? profileImageUrl;
}
