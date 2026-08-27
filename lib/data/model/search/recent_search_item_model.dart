/// Android `RecentSearchItemModel.kt`에 대응.
class RecentSearchItemModel {
  const RecentSearchItemModel({
    required this.id,
    required this.keyword,
    required this.date,
  });

  final int id;
  final String keyword;

  /// "MM.dd" 형식으로 이미 포맷된 문자열.
  final String date;
}
