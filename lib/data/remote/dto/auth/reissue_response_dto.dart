/// Android `ReissueResponseDto.kt`에 대응. `POST /api/v1/auth/reissue` 응답.
class ReissueResponseDto {
  const ReissueResponseDto({
    required this.accessToken,
    required this.refreshToken,
    this.name,
    this.anonymousName,
    this.profileImageUrl,
  });

  factory ReissueResponseDto.fromJson(Map<String, dynamic> json) {
    return ReissueResponseDto(
      accessToken: json['accessToken'] as String,
      refreshToken: json['refreshToken'] as String,
      name: json['name'] as String?,
      anonymousName: json['anonymousName'] as String?,
      profileImageUrl: json['profileImageUrl'] as String?,
    );
  }

  final String accessToken;
  final String refreshToken;
  final String? name;
  final String? anonymousName;
  final String? profileImageUrl;
}
