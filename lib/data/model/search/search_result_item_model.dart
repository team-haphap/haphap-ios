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
  /// 서버가 내려준 카테고리 라벨 그대로 (Android도 String으로 그대로 표시).
  final String category;
  final String stage;
  final String dDay;
  final String title;
}
