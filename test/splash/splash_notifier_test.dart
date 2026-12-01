import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haphap_ios/core/network/network_riverpod.dart';
import 'package:haphap_ios/core/network/token_reissuer.dart';
import 'package:haphap_ios/data/local/datasource/api/local_token_data_source.dart';
import 'package:haphap_ios/data/remote/dto/auth/reissue_response_dto.dart';
import 'package:haphap_ios/data/remote/dto/base_response.dart';
import 'package:haphap_ios/data/remote/service/auth_service.dart';
import 'package:haphap_ios/presentation/splash/splash_notifier.dart';
import 'package:haphap_ios/presentation/splash/splash_riverpod.dart';

String jwt(DateTime exp) {
  String part(Object o) =>
      base64Url.encode(utf8.encode(json.encode(o))).replaceAll('=', '');
  return '${part({'alg': 'HS256'})}.${part({'exp': exp.millisecondsSinceEpoch ~/ 1000})}.sig';
}

class _Tokens implements LocalTokenDataSource {
  _Tokens(this.access, this.refresh, {this.failRefreshSave = false});
  final bool failRefreshSave;
  String? access;
  String? refresh;
  bool cleared = false;
  @override
  Future<String?> getAccessToken() async => access;
  @override
  Future<String?> getRefreshToken() async => refresh;
  @override
  Future<void> setAccessToken(String a) async => access = a;
  @override
  Future<void> setRefreshToken(String r) async {
    if (failRefreshSave) throw Exception('keychain write failed');
    refresh = r;
  }

  @override
  Future<void> clearTokens() async {
    cleared = true;
    access = null;
    refresh = null;
  }
}

class _Auth extends AuthService {
  _Auth(this.status) : super(Dio());
  final int? status; // null → 성공, 그 외 → 해당 HTTP 오류, -1 → 네트워크 오류
  int calls = 0;
  @override
  Future<BaseResponse<ReissueResponseDto>> postReissue(
    String refreshToken,
  ) async {
    calls++;
    final req = RequestOptions(path: '/api/v1/auth/reissue');
    if (status == -1) {
      throw DioException.connectionError(
        requestOptions: req,
        reason: 'offline',
      );
    }
    if (status != null) {
      throw DioException.badResponse(
        statusCode: status!,
        requestOptions: req,
        response: Response(requestOptions: req, statusCode: status),
      );
    }
    return BaseResponse.fromJson({
      'status': 200,
      'code': 'OK',
      'message': 'ok',
      'data': {'accessToken': 'newA', 'refreshToken': 'newR'},
    }, ReissueResponseDto.fromJson);
  }
}

Future<bool?> _run(_Tokens tokens, _Auth auth) async {
  final c = ProviderContainer(
    overrides: [
      localTokenDataSourceProvider.overrideWithValue(tokens),
      reissueAuthServiceProvider.overrideWithValue(auth),
    ],
  );
  addTearDown(c.dispose);
  final sub = c.listen(splashProvider, (_, _) {});
  addTearDown(sub.close);
  await Future<void>.delayed(const Duration(milliseconds: 2100));
  return c.read(splashProvider).isLoggedIn;
}

void main() {
  final future = DateTime.now().add(const Duration(hours: 1));
  final past = DateTime.now().subtract(const Duration(hours: 1));

  test('유효한 Access Token → 홈 (재발급 안 함)', () async {
    final auth = _Auth(null);
    expect(await _run(_Tokens(jwt(future), 'r'), auth), isTrue);
    expect(auth.calls, 0);
  });
  test('만료된 Access Token + 유효한 Refresh Token → 재발급 후 홈', () async {
    final t = _Tokens(jwt(past), 'r');
    expect(await _run(t, _Auth(null)), isTrue);
    expect(t.access, 'newA');
    expect(t.refresh, 'newR');
  });
  test('Refresh Token 만료(재발급 401) → 토큰 삭제 후 로그인', () async {
    final t = _Tokens(jwt(past), 'r');
    expect(await _run(t, _Auth(401)), isFalse);
    expect(t.cleared, isTrue);
  });
  test('Refresh Token 없음 → 로그인', () async {
    expect(await _run(_Tokens(jwt(past), null), _Auth(null)), isFalse);
  });
  test('토큰 없음(신규 사용자) → 로그인', () async {
    expect(await _run(_Tokens(null, null), _Auth(null)), isFalse);
  });
  test('재발급 중 네트워크 오류 → 토큰 유지하고 홈', () async {
    final t = _Tokens(jwt(past), 'r');
    expect(await _run(t, _Auth(-1)), isTrue);
    expect(t.cleared, isFalse);
  });
  test('JWT exp 판정', () {
    final now = DateTime.now();
    expect(isJwtExpired(jwt(future), now), isFalse);
    expect(isJwtExpired(jwt(past), now), isTrue);
    expect(isJwtExpired('not-a-jwt', now), isFalse);
  });
  test('AT가 JWT가 아니어도 RT가 없으면 로그인', () async {
    expect(await _run(_Tokens('not-a-jwt', null), _Auth(null)), isFalse);
  });
  test('재발급 후 RT 저장 실패 → 토큰 전부 삭제하고 로그인', () async {
    final t = _Tokens(jwt(past), 'r', failRefreshSave: true);
    expect(await _run(t, _Auth(null)), isFalse);
    expect(t.cleared, isTrue);
    expect(t.access, isNull);
  });
  test('동시에 재발급을 요청해도 서버에는 한 번만 보낸다', () async {
    final t = _Tokens(jwt(past), 'r');
    final auth = _Auth(null);
    final reissuer = TokenReissuer(t, auth);
    final results = await Future.wait([reissuer.reissue(), reissuer.reissue()]);
    expect(results, everyElement(ReissueOutcome.success));
    expect(auth.calls, 1);
  });
}
