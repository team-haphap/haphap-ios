/// Android `PopularSearchItemModel.kt`에 대응 — 인기 실시간 검색어 한 줄.
class PopularKeywordItemModel {
  const PopularKeywordItemModel({required this.rank, required this.keyword});

  final int rank;
  final String keyword;
}
