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
  /// 서버가 내려준 카테고리 라벨 그대로 (Android도 String으로 그대로 표시).
  final String category;
  final String stage;
  final String dDay;
}
