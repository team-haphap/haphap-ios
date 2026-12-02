import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haphap_ios/core/network/auth_interceptor.dart';
import 'package:haphap_ios/core/network/session_expired_notifier.dart';
import 'package:haphap_ios/core/network/token_authenticator.dart';
import 'package:haphap_ios/core/network/token_reissuer.dart';
import 'package:haphap_ios/core/util/result.dart';
import 'package:haphap_ios/data/local/datasource/api/local_token_data_source.dart';
import 'package:haphap_ios/data/remote/datasource/impl/mypage/mypage_data_source_impl.dart';
import 'package:haphap_ios/data/remote/service/auth_service.dart';
import 'package:haphap_ios/data/remote/service/mypage_service.dart';
import 'package:haphap_ios/data/repository/impl/mypage/mypage_repository_impl.dart';

class MemoryTokens implements LocalTokenDataSource {
  String? access = 'expired-access';
  String? refresh = 'valid-refresh';
  int clears = 0;
  @override
  Future<String?> getAccessToken() async => access;
  @override
  Future<String?> getRefreshToken() async => refresh;
  @override
  Future<void> clearTokens() async {
    access = null;
    refresh = null;
    clears++;
  }

  @override
  Future<void> setAccessToken(String token) async => access = token;
  @override
  Future<void> setRefreshToken(String token) async => refresh = token;
  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    access = accessToken;
    refresh = refreshToken;
  }

  @override
  Future<bool> clearTokensIf(String expectedRefreshToken) async {
    if (refresh != expectedRefreshToken) return false;
    await clearTokens();
    return true;
  }

  @override
  Future<bool> replaceTokensIf(
    String expectedRefreshToken, {
    required String accessToken,
    required String refreshToken,
  }) async {
    if (refresh != expectedRefreshToken) return false;
    await saveTokens(accessToken: accessToken, refreshToken: refreshToken);
    return true;
  }
}

class WithdrawalAdapter implements HttpClientAdapter {
  WithdrawalAdapter({this.refreshStatus = 200, this.retryStatus = 204});
  final int refreshStatus;
  final int retryStatus;
  final requests = <String>[];
  int deletes = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? stream,
    Future<void>? cancel,
  ) async {
    requests.add('${options.method} ${options.path}');
    if (options.path == '/api/v1/auth/reissue') {
      return ResponseBody.fromString(
        jsonEncode({
          'status': refreshStatus,
          'code': 'OK',
          'message': '',
          'data': {'accessToken': 'new-access', 'refreshToken': 'new-refresh'},
        }),
        refreshStatus,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      );
    }
    deletes++;
    expect(options.data, {'reason': 'LOW_USAGE', 'etcReason': null});
    expect(
      options.headers['Authorization'],
      deletes == 1 ? 'Bearer expired-access' : 'Bearer new-access',
    );
    return ResponseBody.fromString(
      '{}',
      deletes == 1 ? 401 : retryStatus,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  for (final retryStatus in [204, 404]) {
    test('만료AT401 → RT 재발급 → 탈퇴 재시도 $retryStatus 이후에만 완료', () async {
      final tokens = MemoryTokens();
      final adapter = WithdrawalAdapter(retryStatus: retryStatus);
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..httpClientAdapter = adapter;
      final plain = Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..httpClientAdapter = adapter;
      addTearDown(dio.close);
      addTearDown(plain.close);
      dio.interceptors.addAll([
        AuthInterceptor(tokens),
        TokenAuthenticator(
          tokens,
          plain,
          SessionExpiredNotifier(),
          TokenReissuer(tokens, AuthService(plain)),
        ),
      ]);
      final repo = MyPageRepositoryImpl(
        MyPageDataSourceImpl(MyPageService(dio)),
        tokens,
        () async => null,
      );
      expect(await repo.deleteMember('LOW_USAGE', null), isA<Ok<void>>());
      expect(adapter.requests, [
        'DELETE /api/v1/members/me',
        'POST /api/v1/auth/reissue',
        'DELETE /api/v1/members/me',
      ]);
      expect(tokens.clears, 1);
      expect(tokens.access, isNull);
    });
  }

  for (final refreshStatus in [401, 500]) {
    test('재발급 $refreshStatus는 거짓 탈퇴완료 금지, 만료와 일시오류 구분', () async {
      final tokens = MemoryTokens();
      final adapter = WithdrawalAdapter(refreshStatus: refreshStatus);
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..httpClientAdapter = adapter;
      final plain = Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..httpClientAdapter = adapter;
      addTearDown(dio.close);
      addTearDown(plain.close);
      final expired = SessionExpiredNotifier();
      var events = 0;
      final sub = expired.event.listen((_) => events++);
      addTearDown(sub.cancel);
      dio.interceptors.addAll([
        AuthInterceptor(tokens),
        TokenAuthenticator(
          tokens,
          plain,
          expired,
          TokenReissuer(tokens, AuthService(plain)),
        ),
      ]);
      final repo = MyPageRepositoryImpl(
        MyPageDataSourceImpl(MyPageService(dio)),
        tokens,
        () async => null,
      );
      expect(await repo.deleteMember('LOW_USAGE', null), isA<Err<void>>());
      await Future<void>.delayed(Duration.zero);
      expect(adapter.deletes, 1);
      expect(events, refreshStatus == 401 ? 1 : 0);
      expect(tokens.access, refreshStatus == 401 ? null : 'expired-access');
    });
  }

  test('재발급 후에도401이면 삭제 여부를 추측하지 않고 실패·토큰 유지', () async {
    final tokens = MemoryTokens();
    final adapter = WithdrawalAdapter(retryStatus: 401);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..httpClientAdapter = adapter;
    final plain = Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..httpClientAdapter = adapter;
    addTearDown(dio.close);
    addTearDown(plain.close);
    dio.interceptors.addAll([
      AuthInterceptor(tokens),
      TokenAuthenticator(
        tokens,
        plain,
        SessionExpiredNotifier(),
        TokenReissuer(tokens, AuthService(plain)),
      ),
    ]);
    final repo = MyPageRepositoryImpl(
      MyPageDataSourceImpl(MyPageService(dio)),
      tokens,
      () async => null,
    );
    expect(await repo.deleteMember('LOW_USAGE', null), isA<Err<void>>());
    expect(tokens.access, 'new-access');
    expect(tokens.clears, 0);
  });
}
