import '../../../domain/entity/home/job_category.dart';
import '../../model/home/home_banner_model.dart';
import '../../model/home/home_summary_model.dart';
import '../../model/home/recent_result_job_model.dart';
import '../../model/home/today_expected_job_model.dart';
import '../../remote/dto/home/home_announcements_response_dto.dart';
import '../../remote/dto/home/home_banner_response_dto.dart';
import '../../remote/dto/home/home_postings_response_dto.dart';
import '../../remote/dto/home/home_today_response_dto.dart';

/// Android `HomeMapper.kt`에 대응.
extension HomeBannerItemDtoMapper on HomeBannerItemDto {
  HomeBannerModel toModel() =>
      HomeBannerModel(id: displayOrder, imageUrl: imageUrl);
}

extension HomeTodayResponseDtoMapper on HomeTodayResponseDto {
  HomeSummaryModel toModel() => HomeSummaryModel(
    sharedResultCount: cumulatedCount,
    ongoingJobCount: onGoingCount,
    announcedTodayCount: announcedCount,
  );
}

extension HomeAnnouncementsDtoMapper on HomeAnnouncementsDto {
  TodayExpectedJobModel toModel() => TodayExpectedJobModel(
    id: id,
    imageUrl: imageUrl,
    company: companyName,
    title: title,
    category: JobCategory.fromLabel(category),
    expectedStage: stageName,
  );
}

extension HomeRecentPostingsDtoMapper on HomeRecentPostingsDto {
  RecentResultJobModel toModel() => RecentResultJobModel(
    id: id,
    imageUrl: imageUrl,
    company: companyName,
    title: title,
    category: JobCategory.fromLabel(category),
    stageLabel: nextStage ?? '',
    dDay: daysUntilNextStage,
  );
}
