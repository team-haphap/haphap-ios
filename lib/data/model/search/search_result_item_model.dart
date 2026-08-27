import '../../../domain/entity/home/job_category.dart';

/// Android `SearchResultItemModel.kt` + `SearchResultPageModel`에 대응.
class SearchResultPageModel {
  const SearchResultPageModel({
    required this.results,
    required this.page,
    required this.size,
    required this.hasNext,
  });

  final List<SearchResultItemModel> results;
  final int page;
  final int size;
  final bool hasNext;
}

class SearchResultItemModel {
  const SearchResultItemModel({
    required this.id,
    required this.imageUrl,
    required this.companyName,
    required this.category,
    required this.stage,
    required this.dDay,
    required this.title,
  });

  final int id;
  final String imageUrl;
  final String companyName;
  final JobCategory category;
  final String stage;
  final String dDay;
  final String title;
}
