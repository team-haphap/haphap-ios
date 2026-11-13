/// Android `PopularListResponseDto.kt`에 대응. `GET /api/v1/search/popular` 응답.
class PopularListResponseDto {
  const PopularListResponseDto({required this.postings});

  factory PopularListResponseDto.fromJson(Map<String, dynamic> json) {
    return PopularListResponseDto(
      postings: (json['postings'] as List)
          .map((e) => PopularItemDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  final List<PopularItemDto> postings;
}

class PopularItemDto {
  const PopularItemDto({
    required this.id,
    required this.title,
    required this.companyName,
    required this.category,
    required this.nextStage,
    required this.daysUntilNextStage,
    required this.imageUrl,
  });

  factory PopularItemDto.fromJson(Map<String, dynamic> json) {
    return PopularItemDto(
      id: json['id'] as int,
      title: json['title'] as String,
      companyName: json['companyName'] as String,
      category: json['category'] as String,
      nextStage: json['nextStage'] as String?,
      daysUntilNextStage: json['daysUntilNextStage'] as String,
      imageUrl: json['imageUrl'] as String,
    );
  }

  final int id;
  final String title;
  final String companyName;
  final String category;
  final String? nextStage;
  final String daysUntilNextStage;
  final String imageUrl;
}
