/// Android `MyPageResponseDto.kt`에 대응. `GET /api/v1/members/me` 응답.
class MyPageResponseDto {
  const MyPageResponseDto({
    required this.name,
    required this.anonymousName,
    required this.email,
    required this.profileImageUrl,
  });

  factory MyPageResponseDto.fromJson(Map<String, dynamic> json) {
    return MyPageResponseDto(
      name: json['name'] as String? ?? '',
      anonymousName: json['anonymousName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      // 프로필 이미지를 설정하지 않은 회원은 null로 온다.
      profileImageUrl: json['profileImageUrl'] as String? ?? '',
    );
  }

  final String name;
  final String anonymousName;
  final String email;
  final String profileImageUrl;
}
