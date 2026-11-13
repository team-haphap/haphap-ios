class KakaoLoginResponseDto {
  const KakaoLoginResponseDto({
    required this.accessToken,
    required this.refreshToken,
    required this.name,
    required this.anonymousName,
    this.isNewUser = false,
  });

  factory KakaoLoginResponseDto.fromJson(Map<String, dynamic> json) {
    return KakaoLoginResponseDto(
      accessToken: json['accessToken'] as String,
      refreshToken: json['refreshToken'] as String,
      // 애플은 최초 로그인 때만 이름을 주고 서버 명세상 필수 필드가 아니라,
      // 비어 오면 파싱 실패로 로그인 전체가 실패하지 않도록 빈 문자열로 받는다.
      name: json['name'] as String? ?? '',
      anonymousName: json['anonymousName'] as String? ?? '',
      isNewUser: json['isNewUser'] as bool? ?? false,
    );
  }

  final String accessToken;
  final String refreshToken;
  final String name;
  final String anonymousName;
  final bool isNewUser;
}
