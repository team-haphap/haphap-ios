/// Android `BannerItemModel.kt`에 대응.
class HomeBannerModel {
  const HomeBannerModel({
    required this.id,
    required this.imageUrl,
    this.linkUrl,
  });

  final int id;
  final String imageUrl;
  final String? linkUrl;
}
