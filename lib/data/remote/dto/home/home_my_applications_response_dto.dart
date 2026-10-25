/// Android `HomeMyApplicationsResponseDto.kt`에 대응.
/// `GET /api/v1/home/my-applications` 응답 — "내 지원을 확인해보세요".
class HomeMyApplicationsResponseDto {
  const HomeMyApplicationsResponseDto({required this.applications});

  factory HomeMyApplicationsResponseDto.fromJson(Map<String, dynamic> json) {
    return HomeMyApplicationsResponseDto(
      applications: (json['applications'] as List)
          .map((e) => HomeMyApplicationDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  final List<HomeMyApplicationDto> applications;
}

class HomeMyApplicationDto {
  const HomeMyApplicationDto({
    required this.postingId,
    required this.companyName,
    required this.title,
    required this.category,
    required this.currentStageStatus,
    required this.dDayLabel,
    required this.logoImageUrl,
  });

  factory HomeMyApplicationDto.fromJson(Map<String, dynamic> json) {
    return HomeMyApplicationDto(
      postingId: json['postingId'] as int,
      companyName: json['companyName'] as String,
      title: json['title'] as String,
      category: json['category'] as String?,
      currentStageStatus: json['currentStageStatus'] as String?,
      dDayLabel: json['dDayLabel'] as String?,
      logoImageUrl: json['logoImageUrl'] as String,
    );
  }

  final int postingId;
  final String companyName;
  final String title;
  final String? category;

  /// null이면 마감된 공고다.
  final String? currentStageStatus;
  final String? dDayLabel;
  final String logoImageUrl;
}
