import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haphap_ios/core/fcm/haphap_notification.dart';
import 'package:haphap_ios/core/fcm/notification_destination.dart';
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

  @override
  Future<bool> replaceTokensIf(
    String expectedRefreshToken, {
    required String accessToken,
    required String refreshToken,
  }) async {
    if (refresh != expectedRefreshToken) return false;
    try {
      await setAccessToken(accessToken);
      await setRefreshToken(refreshToken);
      return true;
    } catch (_) {
      await clearTokens();
      rethrow;
    }
  }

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

  Map<String, Object> card(int id, int daysAgo, {bool confirmed = false}) => {
    'registrationId': id,
    'approvedAt': DateTime.now()
        .subtract(Duration(days: daysAgo))
        .toIso8601String(),
    'confirmed': confirmed,
  };

  Future<SplashState> startWithCards(
    List<Map<String, Object>> cards, {
    NotificationDestination? notification,
  }) async {
    pendingNotification.value = notification;
    addTearDown(() => pendingNotification.value = null);
    final requests = <RequestOptions>[];
    final dio = Dio();
    addTearDown(dio.close);
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) {
          requests.add(request);
          handler.resolve(
            Response(
              requestOptions: request,
              statusCode: 200,
              data: {
                'status': 200,
                'code': 'OK',
                'message': 'ok',
                'data': {'passCards': cards},
              },
            ),
          );
        },
      ),
    );
    final container = ProviderContainer(
      overrides: [
        localTokenDataSourceProvider.overrideWithValue(
          _Tokens(jwt(future), 'r'),
        ),
        dioProvider.overrideWithValue(dio),
      ],
    );
    addTearDown(container.dispose);
    final sub = container.listen(splashProvider, (_, _) {});
    addTearDown(sub.close);
    await Future<void>.delayed(const Duration(milliseconds: 2100));
    expect(
      requests.map((request) => (request.method, request.path)),
      notification == null
          ? [('GET', '/api/v1/pass-cards/unconfirmed')]
          : isEmpty,
    );
    return container.read(splashProvider);
  }

  test('서버의 확인 완료 카드와 만료 카드를 제외하고 최신 미확인 카드를 고른다', () async {
    final state = await startWithCards([
      card(42, 0, confirmed: true),
      card(21, 3),
      card(37, 1),
      card(78, 8),
    ]);
    expect(state.registrationId, 37);
    expect(state.openPassCardStorage, isFalse);
  });

  test('인증 승인 푸시가 있으면 앱 실행 자동 노출을 건너뛴다', () async {
    final state = await startWithCards([
      card(37, 1),
    ], notification: const CardNotification(9));
    expect(state.registrationId, isNull);
    expect(state.openPassCardStorage, isFalse);
    expect(pendingNotification.value, isA<CardNotification>());
  });

  test('7일을 넘긴 미확인 카드만 있으면 보관함을 연다', () async {
    final state = await startWithCards([card(42, 8)]);
    expect(state.registrationId, isNull);
    expect(state.openPassCardStorage, isTrue);
  });

  test('7일을 넘긴 카드가 이미 확인됐으면 홈을 연다', () async {
    final state = await startWithCards([card(42, 8, confirmed: true)]);
    expect(state.registrationId, isNull);
    expect(state.openPassCardStorage, isFalse);
  });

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
  test('AT 없이 RT만 있고 재발급 결과를 모르면 로그인', () async {
    expect(await _run(_Tokens(null, 'r'), _Auth(-1)), isFalse);
  });
  test('재발급 응답 전에 로그아웃되면 늦은 결과로 토큰을 되살리지 않는다', () async {
    final t = _Tokens(jwt(past), 'r');
    final auth = _SlowAuth(() => t.clearTokens());
    final outcome = await TokenReissuer(t, auth).reissue();
    expect(outcome, ReissueOutcome.superseded);
    expect(t.access, isNull);
    expect(t.refresh, isNull);
  });
  test('재발급 401 응답 전에 재로그인했으면 새 세션을 지우지 않는다', () async {
    final t = _Tokens(jwt(past), 'old');
    final auth = _SlowAuth(() async {
      t.access = 'newLoginA';
      t.refresh = 'newLoginR';
    }, status: 401);
    expect(await TokenReissuer(t, auth).reissue(), ReissueOutcome.superseded);
    expect(t.refresh, 'newLoginR');
    expect(t.cleared, isFalse);
  });
  test('재발급으로 이어진 토큰만 같은 세션으로 본다', () async {
    final t = _Tokens('oldA', 'r');
    final reissuer = TokenReissuer(t, _Auth(null));
    expect(await reissuer.reissue(), ReissueOutcome.success);
    expect(reissuer.isSameSession('oldA', 'newA'), isTrue);
    expect(reissuer.isSameSession('oldA', 'otherAccountA'), isFalse);
  });
  test('재발급 저장 중에 물어봐도 끝난 뒤 같은 세션으로 판단한다', () async {
    final t = _Tokens('oldA', 'r');
    final reissuer = TokenReissuer(t, _Auth(null));
    final running = reissuer.reissue();
    await reissuer.settled();
    expect(reissuer.isSameSession('oldA', t.access!), isTrue);
    await running;
  });
  test('저장소 오류가 나도 재발급은 예외 없이 결과를 돌려준다', () async {
    final outcome = await TokenReissuer(_BrokenTokens(), _Auth(null)).reissue();
    expect(outcome, ReissueOutcome.unknown);
  });
}

/// 응답을 돌려주기 직전에 [beforeReply](예: 로그아웃)를 실행한다.
class _SlowAuth extends _Auth {
  _SlowAuth(this.beforeReply, {int? status}) : super(status);
  final Future<void> Function() beforeReply;
  @override
  Future<BaseResponse<ReissueResponseDto>> postReissue(
    String refreshToken,
  ) async {
    await beforeReply();
    return super.postReissue(refreshToken);
  }
}

class _BrokenTokens extends _Tokens {
  _BrokenTokens() : super(null, null);
  @override
  Future<String?> getRefreshToken() async => throw Exception('keychain locked');
}
