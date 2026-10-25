/// Android `HomeRecentResponseDto.kt`에 대응.
/// `GET /api/v1/home/recent-views` 응답 — "최근 내가 본 공고".
class HomeRecentResponseDto {
  const HomeRecentResponseDto({required this.views});

  factory HomeRecentResponseDto.fromJson(Map<String, dynamic> json) {
    return HomeRecentResponseDto(
      views: (json['views'] as List)
          .map((e) => HomeRecentDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  final List<HomeRecentDto> views;
}

class HomeRecentDto {
  const HomeRecentDto({
    required this.postingId,
    required this.companyName,
    required this.title,
    required this.category,
    required this.nextStage,
    required this.dDayLabel,
    required this.logoImageUrl,
  });

  factory HomeRecentDto.fromJson(Map<String, dynamic> json) {
    return HomeRecentDto(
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
