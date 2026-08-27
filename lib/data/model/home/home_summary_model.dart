import '../../../domain/entity/home/home_summary_entity.dart';

class HomeSummaryModel {
  const HomeSummaryModel({
    required this.sharedResultCount,
    required this.ongoingJobCount,
    required this.announcedTodayCount,
  });

  final int sharedResultCount;
  final int ongoingJobCount;
  final int announcedTodayCount;

  HomeSummaryEntity toEntity() {
    return HomeSummaryEntity(
      sharedResultCount: sharedResultCount,
      ongoingJobCount: ongoingJobCount,
      announcedTodayCount: announcedTodayCount,
    );
  }
}
