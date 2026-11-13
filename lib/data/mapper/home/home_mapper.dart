import '../../model/home/home_banner_model.dart';
import '../../model/home/my_application_card_model.dart';
import '../../model/home/popular_job_card_model.dart';
import '../../model/home/recent_job_card_model.dart';
import '../../remote/dto/home/home_banner_response_dto.dart';
import '../../remote/dto/home/home_my_applications_response_dto.dart';
import '../../remote/dto/home/home_popular_response_dto.dart';
import '../../remote/dto/home/home_recent_response_dto.dart';

/// Android `HomeMapper.kt`에 대응.
extension HomeBannerItemDtoMapper on HomeBannerItemDto {
  HomeBannerModel toModel() =>
      HomeBannerModel(id: displayOrder, imageUrl: imageUrl, linkUrl: linkUrl);
}

extension HomeRecentDtoMapper on HomeRecentDto {
  RecentJobCardModel toModel() => RecentJobCardModel(
    id: postingId,
    logoImageUrl: logoImageUrl,
    companyName: companyName,
    title: title,
    category: category ?? '',
    nextStage: nextStage ?? '',
    dDayLabel: dDayLabel ?? '마감',
  );
}

extension HomePopularDtoMapper on HomePopularDto {
  PopularJobCardModel toModel() => PopularJobCardModel(
    id: postingId,
    logoImageUrl: logoImageUrl,
    companyName: companyName,
    title: title,
    category: category ?? '',
    nextStage: nextStage ?? '',
    dDayLabel: dDayLabel ?? '마감',
  );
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
