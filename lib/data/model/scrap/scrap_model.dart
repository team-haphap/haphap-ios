/// Android `ScrapModel.kt`에 대응.
class ScrapModel {
  const ScrapModel({
    required this.postingId,
    required this.logoImageUrl,
    required this.companyName,
    required this.category,
    required this.title,
    this.isScrapped = true,
  });

  final int postingId;
  final String logoImageUrl;
  final String companyName;
  final String category;
  final String title;
  final bool isScrapped;

  ScrapModel copyWith({bool? isScrapped}) => ScrapModel(
    postingId: postingId,
    logoImageUrl: logoImageUrl,
    companyName: companyName,
    category: category,
    title: title,
    isScrapped: isScrapped ?? this.isScrapped,
  );
}
