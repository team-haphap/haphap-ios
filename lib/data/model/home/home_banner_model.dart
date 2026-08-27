import '../../../domain/entity/home/home_banner_entity.dart';

/// Android `BannerItemModel.kt`에 대응.
class HomeBannerModel {
  const HomeBannerModel({required this.id, required this.imageUrl});

  final int id;
  final String imageUrl;

  HomeBannerEntity toEntity() {
    return HomeBannerEntity(id: id, imageUrl: imageUrl);
  }
}
