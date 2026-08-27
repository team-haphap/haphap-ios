import '../../../domain/entity/home/job_category.dart';
import '../../../domain/entity/home/today_expected_job_entity.dart';

/// Android `TodayExpectedCardModel.kt`에 대응.
class TodayExpectedJobModel {
  const TodayExpectedJobModel({
    required this.id,
    required this.imageUrl,
    required this.company,
    required this.title,
    required this.category,
    required this.expectedStage,
  });

  final int id;
  final String imageUrl;
  final String company;
  final String title;
  final JobCategory category;
  final String expectedStage;

  TodayExpectedJobEntity toEntity() {
    return TodayExpectedJobEntity(
      id: id,
      imageUrl: imageUrl,
      company: company,
      title: title,
      category: category,
      expectedStage: expectedStage,
    );
  }
}
