/// Android `MyPageSummaryModel.kt`에 대응.
class MyPageSummaryModel {
  const MyPageSummaryModel({
    required this.nickname,
    required this.profileImageUrl,
    required this.point,
    required this.rejectedCertificationCount,
    required this.approvedCertificationCount,
    required this.hasUpcomingAnnouncement,
    required this.recentPassCardIds,
  });

  /// "익명의 조르디" 형식.
  final String nickname;
  final String profileImageUrl;
  final int point;
  final int rejectedCertificationCount;
  final int approvedCertificationCount;
  final bool hasUpcomingAnnouncement;
  final List<int> recentPassCardIds;
}

/// Android `MyRecentApplicationModel.kt`에 대응. 마이페이지 지원 내역 미리보기 카드.
class MyRecentApplicationModel {
  const MyRecentApplicationModel({
    required this.id,
    required this.title,
    required this.stageName,
    required this.participantCount,
    required this.appliedDate,
    required this.logoImageUrl,
  });

  final int id;
  final String title;
  final String stageName;
  final int participantCount;

  /// "yyyy.MM.dd" 형식.
  final String appliedDate;
  final String logoImageUrl;
}

/// Android `MyPageProfileModel.kt`에 대응. 닉네임은 "익명의 "를 뺀 부분.
class MyPageProfileModel {
  const MyPageProfileModel({
    required this.nickname,
    required this.profileImageUrl,
  });

  final String nickname;
  final String profileImageUrl;
}

/// 닉네임 사용 가능 여부 확인 결과.
enum NicknameValidationResult { available, duplicated, invalid }
