/// Android `PopularJobCardModel.kt`에 대응.
class PopularJobCardModel {
  const PopularJobCardModel({
    required this.id,
    required this.logoImageUrl,
    required this.companyName,
    required this.title,
    required this.category,
    required this.nextStage,
    required this.dDayLabel,
  });

  final int id;
  final String logoImageUrl;
  final String companyName;
  final String title;
  final String category;
  final String nextStage;
  final String dDayLabel;
}
