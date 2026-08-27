/// Android `HomeTodayResponseDto.kt`에 대응. `GET /api/v1/postings/today` 응답.
class HomeTodayResponseDto {
  const HomeTodayResponseDto({
    required this.cumulatedCount,
    required this.onGoingCount,
    required this.announcedCount,
  });

  factory HomeTodayResponseDto.fromJson(Map<String, dynamic> json) {
    return HomeTodayResponseDto(
      cumulatedCount: json['cumulatedCount'] as int,
      onGoingCount: json['onGoingCount'] as int,
      announcedCount: json['announcedCount'] as int,
    );
  }

  final int cumulatedCount;
  final int onGoingCount;
  final int announcedCount;
}
