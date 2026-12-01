import '../../model/home/home_banner_model.dart';
import '../../model/home/my_application_card_model.dart';
import '../../model/home/popular_job_card_model.dart';
import '../../model/home/recent_job_card_model.dart';
import '../../remote/dto/home/home_banner_response_dto.dart';
import '../../remote/dto/home/home_my_applications_response_dto.dart';
import '../../remote/dto/home/home_popular_response_dto.dart';
import '../../remote/dto/home/home_recent_response_dto.dart';

/// 홈 카드 전형 칩(화면설계서 'D-day 칩 표시 정책').
/// - 다음 전형이 없으면(서버: 모든 전형 마감 시 null) → [마감] 칩만
/// - 다음 전형은 있는데 예상 발표일(D-day)이 없으면 → 칩 없음(임의 D-day 금지)
/// - 그 외 → '[다음 전형]' + 서버 라벨(D-n, 확인 중 등, 앞의 '발표'는 뗌)
({String stage, String dDay}) homeCardStage(
  String? nextStage,
  String? dDayLabel,
) {
  final stage = nextStage?.trim() ?? '';
  final dDay = dDayLabel?.trim() ?? '';
  if (stage.isEmpty) return (stage: '', dDay: '마감');
  if (dDay.isEmpty) return (stage: '', dDay: '');
  // 서버는 "발표 확인 중"으로 보내지만 홈 카드 디자인은 "{전형} 확인 중".
  final label = dDay.startsWith('발표 ') ? dDay.substring(3).trim() : dDay;
  return (stage: stage, dDay: label);
}

/// Android `HomeMapper.kt`에 대응.
extension HomeBannerItemDtoMapper on HomeBannerItemDto {
  HomeBannerModel toModel() =>
      HomeBannerModel(id: displayOrder, imageUrl: imageUrl, linkUrl: linkUrl);
}

extension HomeRecentDtoMapper on HomeRecentDto {
  RecentJobCardModel toModel() {
    final stage = homeCardStage(nextStage, dDayLabel);
    return RecentJobCardModel(
      id: postingId,
      logoImageUrl: logoImageUrl,
      companyName: companyName,
      title: title,
      category: category ?? '',
      nextStage: stage.stage,
      dDayLabel: stage.dDay,
    );
  }
}

extension HomePopularDtoMapper on HomePopularDto {
  PopularJobCardModel toModel() {
    final stage = homeCardStage(nextStage, dDayLabel);
    return PopularJobCardModel(
      id: postingId,
      logoImageUrl: logoImageUrl,
      companyName: companyName,
      title: title,
      category: category ?? '',
      nextStage: stage.stage,
      dDayLabel: stage.dDay,
    );
  }
}

extension HomeMyApplicationDtoMapper on HomeMyApplicationDto {
  MyApplicationCardModel toModel() => MyApplicationCardModel(
    id: postingId,
    logoImageUrl: logoImageUrl,
    companyName: companyName,
    title: title,
    category: category ?? '',
    currentStageStatus: currentStageStatus,
    dDayLabel: dDayLabel ?? '마감',
  );
}
