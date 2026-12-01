abstract class LocalTokenDataSource {
  Future<String?> getAccessToken();

  Future<String?> getRefreshToken();

  Future<void> setAccessToken(String accessToken);

  Future<void> setRefreshToken(String refreshToken);

  Future<void> clearTokens();

  /// 로그인 응답의 두 토큰을 함께 저장한다. 하나라도 실패하면 둘 다 지우고
  /// 예외를 다시 던진다(새 AT + 이전 RT가 남는 것 방지).
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  });

  /// 저장된 Refresh Token이 [expectedRefreshToken]일 때만 두 토큰을 바꾼다.
  /// 확인과 저장을 한 번에 처리해서, 그 사이 로그아웃·재로그인이 끼어들 수 없다.
  /// 바꿨으면 true, 그 사이 토큰이 바뀌어 있었으면 false.
  /// 저장이 일부만 되면 두 토큰을 모두 지우고 예외를 다시 던진다.
  Future<bool> replaceTokensIf(
    String expectedRefreshToken, {
    required String accessToken,
    required String refreshToken,
  });

  /// 저장된 Refresh Token이 [expectedRefreshToken]일 때만 두 토큰을 지운다.
  Future<bool> clearTokensIf(String expectedRefreshToken);
}
