import '../../../domain/entity/home/job_category.dart';

/// Android `JobItemModel.kt`에 대응.
class JobListItemModel {
  const JobListItemModel({
    required this.id,
    required this.imageUrl,
    required this.company,
    required this.title,
    required this.category,
    required this.stage,
    required this.dDay,
  });

  final int id;
  final String imageUrl;
  final String company;
  final String title;
  final JobCategory category;
  final String stage;
  final String dDay;
}
