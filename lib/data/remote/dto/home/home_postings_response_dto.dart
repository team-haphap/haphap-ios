/// Android `HomePostingsResponseDto.kt`에 대응.
/// `GET /api/v1/postings` 응답 — "최근 결과가 올라온 공고".
class HomePostingsResponseDto {
  const HomePostingsResponseDto({required this.postings});

  factory HomePostingsResponseDto.fromJson(Map<String, dynamic> json) {
    return HomePostingsResponseDto(
      postings: (json['postings'] as List)
          .map((e) => HomeRecentPostingsDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  final List<HomeRecentPostingsDto> postings;
}

class HomeRecentPostingsDto {
  const HomeRecentPostingsDto({
    required this.id,
    required this.title,
    required this.companyName,
    required this.category,
    required this.nextStage,
    required this.daysUntilNextStage,
    required this.imageUrl,
  });

  factory HomeRecentPostingsDto.fromJson(Map<String, dynamic> json) {
    return HomeRecentPostingsDto(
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
