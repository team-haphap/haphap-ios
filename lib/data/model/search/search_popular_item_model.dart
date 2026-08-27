import '../../../domain/entity/home/job_category.dart';

/// Android `SearchPopularItemModel.kt`에 대응.
class SearchPopularItemModel {
  const SearchPopularItemModel({
    required this.id,
    required this.imageUrl,
    required this.category,
    required this.nextStage,
    required this.dDay,
    required this.companyName,
    required this.title,
  });

  final int id;
  final String imageUrl;
  final JobCategory category;
  final String nextStage;
  final String dDay;
  final String companyName;
  final String title;
}
