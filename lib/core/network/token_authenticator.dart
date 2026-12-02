import 'package:dio/dio.dart';

import '../../data/local/datasource/api/local_token_data_source.dart';
import 'session_expired_notifier.dart';
import 'token_reissuer.dart';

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
    this._reissuer,
  );

  final LocalTokenDataSource _tokenDataSource;
  final Dio _plainDio;
  final SessionExpiredNotifier _sessionExpiredNotifier;
  final TokenReissuer _reissuer;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    try {
      await _handle401(err, handler);
    } catch (_) {
      // 토큰 저장소 오류 등으로 처리 중 예외가 나도 요청이 멈추지 않게 원래 오류로 끝낸다.
      handler.next(err);
    }
  }

  Future<void> _handle401(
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

    // 토큰 없이 보낸 요청(카카오·애플 로그인 등)의 401은 세션 만료가 아니라
    // 그 요청 자체의 실패다. 세션 만료로 처리하면 로그인 화면에서 앱이
    // 재시작돼 실패 토스트 흐름이 끊긴다.
    if (failedAccessToken == null || failedAccessToken.isEmpty) {
      return handler.next(err);
    }
    final currentAccessToken = await _tokenDataSource.getAccessToken();

    // 다른 요청이 이미 재발급을 마친 경우 새 토큰으로 재시도. 단, 같은 세션에서
    // 이어진 토큰일 때만 — 로그아웃 후 다른 계정으로 로그인했다면 이전 계정의
    // 요청을 새 계정 권한으로 다시 보내면 안 된다.
    if (currentAccessToken != null &&
        currentAccessToken.isNotEmpty &&
        currentAccessToken != failedAccessToken) {
      // 다른 곳(스플래시 등)의 재발급이 저장 중이면 기록까지 끝난 뒤 판단한다.
      await _reissuer.settled();
      final latest = await _tokenDataSource.getAccessToken();
      if (latest != null &&
          latest.isNotEmpty &&
          _reissuer.isSameSession(failedAccessToken, latest)) {
        return _retry(request, latest, err, handler);
      }
      return handler.next(err);
    }

    // 다른 요청이 이미 세션을 만료시킨 경우(토큰을 들고 나갔는데 지금은 비어 있음).
    // Android는 `Channel.CONFLATED`가 중복 이벤트를 합쳐주지만, 여기서는 broadcast
    // 스트림이라 직접 막지 않으면 로그인 화면 재시작이 요청 수만큼 일어난다.
    if (currentAccessToken == null || currentAccessToken.isEmpty) {
      return handler.next(err);
    }

    switch (await _reissuer.reissue()) {
      case ReissueOutcome.success:
        final accessToken = await _tokenDataSource.getAccessToken();
        if (accessToken == null ||
            accessToken.isEmpty ||
            !_reissuer.isSameSession(failedAccessToken, accessToken)) {
          return handler.next(err);
        }
        return _retry(request, accessToken, err, handler);
      case ReissueOutcome.expired:
        // refreshToken이 없거나 무효한 경우에만 세션 만료 처리
        _sessionExpiredNotifier.notifySessionExpired();
        return handler.next(err);
      case ReissueOutcome.unknown:
        // 네트워크 오류, 5xx는 토큰 유지
        return handler.next(err);
      case ReissueOutcome.superseded:
        // 이미 다른 세션(재로그인 등)으로 바뀌었다 — 새 세션을 끊지 않는다.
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
    // multipart 본문은 한 번 보내면 다시 못 쓰므로 새로 만든다(합격 인증 업로드).
    final data = request.data;
    if (data is FormData) request.data = data.clone();
    request.extra[_retryCountKey] =
        (request.extra[_retryCountKey] as int? ?? 0) + 1;
    try {
      handler.resolve(await _plainDio.fetch<dynamic>(request));
    } on DioException catch (e) {
      handler.next(e);
    }
  }
}
