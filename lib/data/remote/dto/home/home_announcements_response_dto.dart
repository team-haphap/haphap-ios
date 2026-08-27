/// Android `HomeAnnouncementsResponseDto.kt`에 대응.
/// `GET /api/v1/postings/announcements` 응답 — "오늘 발표 예상 공고".
class HomeAnnouncementsResponseDto {
  const HomeAnnouncementsResponseDto({required this.postings});

  factory HomeAnnouncementsResponseDto.fromJson(Map<String, dynamic> json) {
    return HomeAnnouncementsResponseDto(
      postings: (json['postings'] as List)
          .map((e) => HomeAnnouncementsDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  final List<HomeAnnouncementsDto> postings;
}

class HomeAnnouncementsDto {
  const HomeAnnouncementsDto({
    required this.id,
    required this.title,
    required this.companyName,
    required this.category,
    required this.stageName,
    required this.imageUrl,
  });

  factory HomeAnnouncementsDto.fromJson(Map<String, dynamic> json) {
    return HomeAnnouncementsDto(
      id: json['id'] as int,
      title: json['title'] as String,
      companyName: json['companyName'] as String,
      category: json['category'] as String,
      stageName: json['stageName'] as String,
      imageUrl: json['imageUrl'] as String,
    );
  }

  final int id;
  final String title;
  final String companyName;
  final String category;
  final String stageName;
  final String imageUrl;
}
