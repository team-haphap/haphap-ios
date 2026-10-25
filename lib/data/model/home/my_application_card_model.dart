/// Android `MyApplicationCardModel.kt`에 대응.
class MyApplicationCardModel {
  const MyApplicationCardModel({
    required this.id,
    required this.logoImageUrl,
    required this.companyName,
    required this.title,
    required this.category,
    required this.currentStageStatus,
    required this.dDayLabel,
  });

  final int id;
  final String logoImageUrl;
  final String companyName;
  final String title;
  final String category;

  /// null이면 마감, 빈 문자열이면 칩을 표시하지 않는다.
  final String? currentStageStatus;
  final String dDayLabel;
}
