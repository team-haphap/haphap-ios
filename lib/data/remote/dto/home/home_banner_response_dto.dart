/// Android `HomeBannerResponseDto.kt`에 대응. `GET /api/v1/banners` 응답.
class HomeBannerListDto {
  const HomeBannerListDto({required this.banners});

  factory HomeBannerListDto.fromJson(Map<String, dynamic> json) {
    return HomeBannerListDto(
      banners: (json['banners'] as List)
          .map((e) => HomeBannerItemDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  final List<HomeBannerItemDto> banners;
}

class HomeBannerItemDto {
  const HomeBannerItemDto({
    required this.imageUrl,
    required this.displayOrder,
    this.linkUrl,
  });

  factory HomeBannerItemDto.fromJson(Map<String, dynamic> json) {
    return HomeBannerItemDto(
      imageUrl: json['imageUrl'] as String,
      displayOrder: json['displayOrder'] as int,
      linkUrl: json['linkUrl'] as String?,
    );
  }

  final String imageUrl;
  final int displayOrder;
  final String? linkUrl;
}
