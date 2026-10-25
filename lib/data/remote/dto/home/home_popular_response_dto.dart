/// Android `HomePopularResponseDto.kt`에 대응.
/// `GET /api/v1/home/popular-postings` 응답 — "다른 사용자들이 많이 보는 공고".
class HomePopularResponseDto {
  const HomePopularResponseDto({required this.views});

  factory HomePopularResponseDto.fromJson(Map<String, dynamic> json) {
    return HomePopularResponseDto(
      views: (json['views'] as List)
          .map((e) => HomePopularDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  final List<HomePopularDto> views;
}

class HomePopularDto {
  const HomePopularDto({
    required this.postingId,
    required this.companyName,
    required this.title,
    required this.category,
    required this.nextStage,
    required this.dDayLabel,
    required this.logoImageUrl,
  });

  factory HomePopularDto.fromJson(Map<String, dynamic> json) {
    return HomePopularDto(
      postingId: json['postingId'] as int,
      companyName: json['companyName'] as String,
      title: json['title'] as String,
      category: json['category'] as String?,
      nextStage: json['nextStage'] as String?,
      dDayLabel: json['dDayLabel'] as String?,
      logoImageUrl: json['logoImageUrl'] as String,
    );
  }

  final int postingId;
  final String companyName;
  final String title;
  final String? category;
  final String? nextStage;
  final String? dDayLabel;
  final String logoImageUrl;
}
