import '../../../domain/entity/home/job_category.dart';
import '../../../domain/entity/home/recent_result_job_entity.dart';

class RecentResultJobModel {
  const RecentResultJobModel({
    required this.id,
    required this.imageUrl,
    required this.company,
    required this.title,
    required this.category,
    required this.stageLabel,
    required this.dDay,
  });

  final int id;
  final String imageUrl;
  final String company;
  final String title;
  final JobCategory category;
  final String stageLabel;
  final String dDay;

  RecentResultJobEntity toEntity() {
    return RecentResultJobEntity(
      id: id,
      imageUrl: imageUrl,
      company: company,
      title: title,
      category: category,
      stageLabel: stageLabel,
      dDay: dDay,
    );
  }
}
