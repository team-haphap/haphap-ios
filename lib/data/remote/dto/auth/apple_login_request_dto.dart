/// `POST /api/v1/auth/apple` 요청 본문. [name]은 애플이 이름을 넘겨주는
/// 최초 로그인 때만 채워진다.
class AppleLoginRequestDto {
  const AppleLoginRequestDto({
    required this.identityToken,
    required this.authorizationCode,
    this.name,
  });

  final String identityToken;
  final String authorizationCode;
  final String? name;

  Map<String, dynamic> toJson() => {
    'identityToken': identityToken,
    'authorizationCode': authorizationCode,
    if (name != null) 'name': name,
  };
}
