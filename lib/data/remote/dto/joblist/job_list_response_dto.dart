/// Android `JobListResponseDto.kt`에 대응. `GET /api/v1/postings/all` 응답.
class JobListResponseDto {
  const JobListResponseDto({required this.postings});

  factory JobListResponseDto.fromJson(Map<String, dynamic> json) {
    return JobListResponseDto(
      postings: (json['postings'] as List)
          .map((e) => JobListItemDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  final List<JobListItemDto> postings;
}

class JobListItemDto {
  const JobListItemDto({
    required this.id,
    required this.title,
    required this.companyName,
    required this.category,
    required this.nextStage,
    required this.daysUntilNextStage,
    required this.imageUrl,
  });

  factory JobListItemDto.fromJson(Map<String, dynamic> json) {
    return JobListItemDto(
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
