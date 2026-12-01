import 'package:dio/dio.dart';

import '../../data/local/datasource/api/local_token_data_source.dart';

/// Android `TokenInterceptor.kt`에 대응 — 저장된 액세스 토큰을 모든 요청에
/// 자동으로 붙인다.
///
/// `/api/v1/auth/reissue`처럼 리프레시 토큰이 필요한 엔드포인트는 자기
/// 요청에 직접 `Authorization` 헤더를 지정해서 이 기본 동작을 덮어쓴다.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._localTokenDataSource);

  final LocalTokenDataSource _localTokenDataSource;

  /// 토큰 없이 호출하는 로그인 API — 남아 있던 AT가 붙어 401이 세션 만료로
  /// 처리되면 로그인 화면이 재시작돼 실패 토스트 흐름이 끊긴다.
  static const _unauthenticatedPaths = {
    '/api/v1/auth/kakao',
    '/api/v1/auth/apple',
  };

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!options.headers.containsKey('Authorization') &&
        !_unauthenticatedPaths.contains(options.path)) {
      try {
        final accessToken = await _localTokenDataSource.getAccessToken();
        if (accessToken != null && accessToken.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $accessToken';
        }
      } catch (_) {
        // 저장소 읽기 오류로 요청이 멈추지 않게 토큰 없이 보낸다(서버가 401 처리).
      }
    }
    handler.next(options);
  }
}
