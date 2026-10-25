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
  /// 서버가 내려준 카테고리 라벨 그대로 (Android도 String으로 그대로 표시).
  final String category;
  final String nextStage;
  final String dDay;
  final String companyName;
  final String title;
}
