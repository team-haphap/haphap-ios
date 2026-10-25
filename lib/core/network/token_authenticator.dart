import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../data/local/datasource/api/local_token_data_source.dart';
import '../../data/remote/service/auth_service.dart';
import 'session_expired_notifier.dart';

const _authorization = 'Authorization';
const _bearerPrefix = 'Bearer';
const _maxRetryCount = 1;
const _httpUnauthorized = 401;
const _retryCountKey = 'retryCount';

/// Android `TokenAuthenticator.kt`(OkHttp `Authenticator`)에 대응 — 401이
/// 오면 refresh token으로 재발급받고 원래 요청을 한 번 더 보낸다.
///
/// [QueuedInterceptor]라서 401이 동시에 여러 개 와도 하나씩 처리된다
/// (Android의 `synchronized`에 해당). 재발급/재시도 요청은 이 인터셉터가 없는
/// [_plainDio]로 보내서, 큐 안에서 자기 자신을 기다리는 데드락을 피한다.
class TokenAuthenticator extends QueuedInterceptor {
  TokenAuthenticator(
    this._tokenDataSource,
    this._plainDio,
    this._sessionExpiredNotifier,
  ) : _authService = AuthService(_plainDio);

  final LocalTokenDataSource _tokenDataSource;
  final Dio _plainDio;
  final AuthService _authService;
  final SessionExpiredNotifier _sessionExpiredNotifier;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;
    final retryCount = request.extra[_retryCountKey] as int? ?? 0;
    if (err.response?.statusCode != _httpUnauthorized ||
        retryCount >= _maxRetryCount) {
      return handler.next(err);
    }

    final failedAccessToken = (request.headers[_authorization] as String?)
        ?.replaceFirst('$_bearerPrefix ', '');
    final currentAccessToken = await _tokenDataSource.getAccessToken();

    // 다른 요청이 이미 재발급을 마친 경우 새 토큰으로 재시도
    if (currentAccessToken != null &&
        currentAccessToken.isNotEmpty &&
        currentAccessToken != failedAccessToken) {
      return _retry(request, currentAccessToken, err, handler);
    }

    // 다른 요청이 이미 세션을 만료시킨 경우(토큰을 들고 나갔는데 지금은 비어 있음).
    // Android는 `Channel.CONFLATED`가 중복 이벤트를 합쳐주지만, 여기서는 broadcast
    // 스트림이라 직접 막지 않으면 로그인 화면 재시작이 요청 수만큼 일어난다.
    if (failedAccessToken != null &&
        failedAccessToken.isNotEmpty &&
        (currentAccessToken == null || currentAccessToken.isEmpty)) {
      return handler.next(err);
    }

    final refreshToken = await _tokenDataSource.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      await _expireSession();
      return handler.next(err);
    }

    try {
      final tokens = (await _authService.postReissue(
        '$_bearerPrefix $refreshToken',
      )).checkData();
      await _tokenDataSource.setAccessToken(tokens.accessToken);
      await _tokenDataSource.setRefreshToken(tokens.refreshToken);
      return _retry(request, tokens.accessToken, err, handler);
    } catch (e) {
      debugPrint('token reissue failed: $e');
      // refreshToken이 무효한 경우에만 세션 만료 처리 (네트워크 오류, 5xx는 토큰 유지)
      if (e is DioException && e.response?.statusCode == _httpUnauthorized) {
        await _expireSession();
      }
      return handler.next(err);
    }
  }

  Future<void> _retry(
    RequestOptions request,
    String accessToken,
    DioException originalError,
    ErrorInterceptorHandler handler,
  ) async {
    request.headers[_authorization] = '$_bearerPrefix $accessToken';
    request.extra[_retryCountKey] =
        (request.extra[_retryCountKey] as int? ?? 0) + 1;
    try {
      handler.resolve(await _plainDio.fetch<dynamic>(request));
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  Future<void> _expireSession() async {
    await _tokenDataSource.clearTokens();
    _sessionExpiredNotifier.notifySessionExpired();
  }
}
