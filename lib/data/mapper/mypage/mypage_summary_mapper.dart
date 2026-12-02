import '../../../core/extensions/date_time_ext.dart';
import '../../model/myapplication/my_application_model.dart';
import '../../model/mypage/mypage_summary_model.dart';
import '../../remote/dto/mypage/mypage_summary_response_dto.dart';

/// Android `MyPageMapper.kt`의 마이페이지 요약/지원 내역 변환에 대응.
const closedStageLabel = '마감';
const anonymousPrefix = '익명의 ';

extension MyPageSummaryResponseDtoMapper on MyPageSummaryResponseDto {
  MyPageSummaryModel toModel() => MyPageSummaryModel(
    nickname: nickname,
    profileImageUrl: profileImageUrl ?? '',
    point: point,
    rejectedCertificationCount: rejectedCount,
    approvedCertificationCount: approvedCount,
    hasUpcomingAnnouncement: hasUpcomingAnnouncement,
    recentPassCardIds: recentPassCardIds,
  );
}

extension MyRegistrationPreviewDtoMapper on MyRegistrationPreviewDto {
  MyRecentApplicationModel toModel() => MyRecentApplicationModel(
    id: postingId,
    title: title,
    stageName: currentState,
    participantCount: applicantCount,
    appliedDate: appliedAt.toDotDate(),
    logoImageUrl: logoImageUrl,
  );
}

extension MyApplicationResponseDtoMapper on MyApplicationResponseDto {
  MyApplicationListModel toModel() => MyApplicationListModel(
    inProgressCount: inProgressCount,
    closedCount: allClosedCount,
    applicationList: registrations
        .map(
          (dto) => MyApplicationModel(
            postingId: dto.postingId,
            companyName: dto.companyName,
            title: dto.title,
            logoImageUrl: dto.logoImageUrl,
            currentStage: dto.currentState ?? closedStageLabel,
            isClosed:
                dto.currentState == null ||
                dto.currentState == closedStageLabel,
            result: dto.myResult,
          ),
        )
        .toList(),
  );
}

/// "익명의 김합합" → "김합합".
String removeAnonymousPrefix(String anonymousName) =>
    anonymousName.startsWith(anonymousPrefix)
    ? anonymousName.substring(anonymousPrefix.length)
    : anonymousName;
