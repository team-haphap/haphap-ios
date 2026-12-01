import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/network_riverpod.dart';
import '../../data/local/datasource/api/local_token_data_source.dart';
import '../../data/remote/service/auth_service.dart';

const _minSplashDelay = Duration(milliseconds: 2000);
const _httpUnauthorized = 401;

/// 만료 직전 토큰으로 홈에 들어가자마자 401이 나는 것을 막는 여유 시간.
const _expiryMargin = Duration(seconds: 30);

/// 스플래시 토큰 재발급용 [AuthService] — 세션 만료 처리가 없는 Dio를 쓴다.
final splashAuthServiceProvider = Provider<AuthService>(
  (ref) => AuthService(ref.read(plainDioProvider)),
);

class SplashState {
  const SplashState({this.isLoggedIn});

  /// null이면 아직 확인 중.
  final bool? isLoggedIn;
}

/// 화면설계서 '스플래시' — 앱 실행 시 2초 노출하고 그 사이 토큰을 확인한다.
/// - Access Token이 유효하면 홈
/// - 만료됐으면 Refresh Token으로 재발급 후 홈
/// - Refresh Token이 없거나 만료(재발급 401)면 로그인
/// 네트워크 오류 등으로 재발급 결과를 알 수 없으면 토큰을 지우지 않고 홈으로
/// 보낸다(이후 요청에서 [TokenAuthenticator]가 같은 규칙으로 다시 처리).
class SplashNotifier extends AutoDisposeNotifier<SplashState> {
  @override
  SplashState build() {
    _checkLoginState();
    return const SplashState();
  }

  Future<void> _checkLoginState() async {
    var isLoggedIn = false;
    try {
      final results = await Future.wait([
        _resolveLoginState(),
        Future<void>.delayed(_minSplashDelay).then((_) => false),
      ]);
      isLoggedIn = results.first;
    } catch (e) {
      // 토큰 확인이 실패해도 스플래시에 멈춰 있으면 안 되니 로그인으로 보낸다.
      debugPrint('스플래시 토큰 확인 실패: $e');
    }
    state = SplashState(isLoggedIn: isLoggedIn);
  }

  Future<bool> _resolveLoginState() async {
    final tokens = ref.read(localTokenDataSourceProvider);
    final accessToken = await tokens.getAccessToken();
    final refreshToken = await tokens.getRefreshToken();
    final hasAccess = accessToken != null && accessToken.isNotEmpty;
    final hasRefresh = refreshToken != null && refreshToken.isNotEmpty;

    if (hasAccess && !isJwtExpired(accessToken, DateTime.now())) return true;
    if (!hasRefresh) {
      if (hasAccess) await tokens.clearTokens();
      return false;
    }
    return _reissue(tokens, refreshToken);
  }

  Future<bool> _reissue(
    LocalTokenDataSource tokens,
    String refreshToken,
  ) async {
    try {
      final reissued =
          (await ref
                  .read(splashAuthServiceProvider)
                  .postReissue('Bearer $refreshToken'))
              .checkData();
      await tokens.setAccessToken(reissued.accessToken);
      await tokens.setRefreshToken(reissued.refreshToken);
      return true;
    } on DioException catch (e) {
      if (e.response?.statusCode == _httpUnauthorized) {
        await tokens.clearTokens();
        return false;
      }
      debugPrint('스플래시 토큰 재발급 실패(토큰 유지): $e');
      return true;
    }
  }
}

/// JWT의 `exp`(초)로 만료 여부를 본다. 읽을 수 없으면 만료되지 않은 것으로
/// 보고 서버(401 → 재발급)에 맡긴다.
@visibleForTesting
bool isJwtExpired(String token, DateTime now) {
  try {
    final parts = token.split('.');
    if (parts.length != 3) return false;
    final payload = json.decode(
      utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
    );
    final exp = payload is Map ? payload['exp'] : null;
    if (exp is! num) return false;
    final expiresAt = DateTime.fromMillisecondsSinceEpoch(exp.toInt() * 1000);
    return !now.isBefore(expiresAt.subtract(_expiryMargin));
  } catch (_) {
    return false;
  }
}
