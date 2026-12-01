import '../joblist/job_list_item_model.dart';

/// Android `SearchResultPageModel`에 대응. 카드 한 장은 공고 리스트와 같은
/// [JobListItemModel]을 쓴다(같은 카드·같은 칩 규칙).
class SearchResultPageModel {
  const SearchResultPageModel({
    required this.results,
    required this.page,
    required this.size,
    required this.hasNext,
  });

  final List<JobListItemModel> results;
  final int page;
  final int size;
  final bool hasNext;
}
