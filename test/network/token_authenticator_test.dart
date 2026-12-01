import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haphap_ios/core/network/auth_interceptor.dart';
import 'package:haphap_ios/core/network/session_expired_notifier.dart';
import 'package:haphap_ios/core/network/token_authenticator.dart';
import 'package:haphap_ios/core/network/token_reissuer.dart';
import 'package:haphap_ios/data/local/datasource/api/local_token_data_source.dart';
import 'package:haphap_ios/data/remote/service/auth_service.dart';

class _EmptyTokens implements LocalTokenDataSource {
  bool cleared = false;
  @override
  Future<String?> getAccessToken() async => null;
  @override
  Future<String?> getRefreshToken() async => null;
  @override
  Future<void> setAccessToken(String a) async {}
  @override
  Future<void> setRefreshToken(String r) async {}
  @override
  Future<void> clearTokens() async => cleared = true;
  @override
  Future<bool> replaceTokensIf(
    String expectedRefreshToken, {
    required String accessToken,
    required String refreshToken,
  }) async => false;
  @override
  Future<bool> clearTokensIf(String expectedRefreshToken) async => false;
  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {}
}

class _Handler extends ErrorInterceptorHandler {
  DioException? passed;
  @override
  void next(DioException err) => passed = err;
}

void main() {
  test('토큰 없이 보낸 로그인 요청의 401은 세션 만료로 처리하지 않는다', () async {
    final tokens = _EmptyTokens();
    final notifier = SessionExpiredNotifier();
    var expired = 0;
    final sub = notifier.event.listen((_) => expired++);
    final dio = Dio();
    final auth = TokenAuthenticator(
      tokens,
      dio,
      notifier,
      TokenReissuer(tokens, AuthService(dio)),
    );
    final req = RequestOptions(path: '/api/v1/auth/kakao');
    final err = DioException.badResponse(
      statusCode: 401,
      requestOptions: req,
      response: Response(requestOptions: req, statusCode: 401),
    );
    final handler = _Handler();
    await auth.onError(err, handler);
    await Future<void>.delayed(Duration.zero);
    expect(handler.passed, same(err));
    expect(expired, 0);
    expect(tokens.cleared, isFalse);
    await sub.cancel();
  });

  test('로그아웃 후 다른 계정으로 로그인했으면 이전 요청을 새 계정으로 재시도하지 않는다', () async {
    final tokens = _OtherAccountTokens();
    final dio = Dio();
    final auth = TokenAuthenticator(
      tokens,
      dio,
      SessionExpiredNotifier(),
      TokenReissuer(tokens, AuthService(dio)),
    );
    final req = RequestOptions(
      path: '/api/v1/mypage',
      method: 'PATCH',
      headers: {'Authorization': 'Bearer accountA'},
    );
    final err = DioException.badResponse(
      statusCode: 401,
      requestOptions: req,
      response: Response(requestOptions: req, statusCode: 401),
    );
    final handler = _Handler();
    await auth.onError(err, handler);
    expect(handler.passed, same(err));
    expect(req.headers['Authorization'], 'Bearer accountA');
  });
  test('토큰 읽기 오류가 나도 요청은 멈추지 않고 진행된다', () async {
    final options = RequestOptions(path: '/api/v1/home/my-applications');
    final handler = _ReqHandler();
    AuthInterceptor(_ThrowingTokens()).onRequest(options, handler);
    await Future<void>.delayed(Duration.zero);
    expect(handler.forwarded, isTrue);
  });
  test('로그인 API에는 남아 있던 AT를 붙이지 않는다', () async {
    final interceptor = AuthInterceptor(_StaleTokens());
    for (final path in ['/api/v1/auth/kakao', '/api/v1/auth/apple']) {
      final options = RequestOptions(path: path);
      final handler = _ReqHandler();
      interceptor.onRequest(options, handler);
      await Future<void>.delayed(Duration.zero);
      expect(
        options.headers.containsKey('Authorization'),
        isFalse,
        reason: path,
      );
    }
    final other = RequestOptions(path: '/api/v1/home/my-applications');
    interceptor.onRequest(other, _ReqHandler());
    await Future<void>.delayed(Duration.zero);
    expect(other.headers['Authorization'], 'Bearer stale');
  });
}

class _StaleTokens extends _EmptyTokens {
  @override
  Future<String?> getAccessToken() async => 'stale';
}

class _ReqHandler extends RequestInterceptorHandler {
  bool forwarded = false;
  @override
  void next(RequestOptions requestOptions) => forwarded = true;
}

class _ThrowingTokens extends _EmptyTokens {
  @override
  Future<String?> getAccessToken() async => throw Exception('keychain locked');
}

class _OtherAccountTokens extends _EmptyTokens {
  @override
  Future<String?> getAccessToken() async => 'accountB';
}
