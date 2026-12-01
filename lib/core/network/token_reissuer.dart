import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../data/local/datasource/api/local_token_data_source.dart';
import '../../data/remote/service/auth_service.dart';

const _httpUnauthorized = 401;

enum ReissueOutcome {
  /// 새 토큰 두 개를 모두 저장했다.
  success,

  /// Refresh Token이 없거나 서버가 거부했다(401). 토큰은 지운 상태다.
  expired,

  /// 네트워크 오류·5xx 등으로 결과를 알 수 없다. 토큰은 그대로 둔다.
  unknown,
}

/// 토큰 재발급을 한 곳에서만 실행한다.
///
/// 스플래시와 [TokenAuthenticator](일반 API 401)가 동시에 재발급하면 서버가
/// Refresh Token을 회전시킬 때 한쪽이 다른 쪽의 새 토큰을 덮거나 지울 수 있다.
/// 진행 중인 재발급이 있으면 새로 요청하지 않고 그 결과를 함께 기다린다.
class TokenReissuer {
  TokenReissuer(this._tokens, this._authService);

  final LocalTokenDataSource _tokens;
  final AuthService _authService;
  Future<ReissueOutcome>? _inFlight;

  Future<ReissueOutcome> reissue() =>
      _inFlight ??= _run().whenComplete(() => _inFlight = null);

  Future<ReissueOutcome> _run() async {
    try {
      return await _runUnsafe();
    } catch (e) {
      // 저장소(Keychain) 오류 등 — 호출한 쪽(401 처리)이 멈추지 않게 결과로 돌려준다.
      debugPrint('token reissue error: $e');
      return ReissueOutcome.unknown;
    }
  }

  Future<ReissueOutcome> _runUnsafe() async {
    final refreshToken = await _tokens.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      await _tokens.clearTokens();
      return ReissueOutcome.expired;
    }

    final String accessToken;
    final String newRefreshToken;
    try {
      final data = (await _authService.postReissue(
        'Bearer $refreshToken',
      )).checkData();
      accessToken = data.accessToken;
      newRefreshToken = data.refreshToken;
    } on DioException catch (e) {
      if (e.response?.statusCode == _httpUnauthorized) {
        if (await _tokens.getRefreshToken() == refreshToken) {
          await _tokens.clearTokens();
        }
        return ReissueOutcome.expired;
      }
      debugPrint('token reissue failed (tokens kept): $e');
      return ReissueOutcome.unknown;
    } catch (e) {
      debugPrint('token reissue failed (tokens kept): $e');
      return ReissueOutcome.unknown;
    }

    // 응답을 기다리는 사이 로그아웃·탈퇴·재로그인으로 토큰이 바뀌었으면
    // 늦게 온 결과로 덮어쓰지 않는다(로그아웃한 계정이 되살아나는 것 방지).
    if (await _tokens.getRefreshToken() != refreshToken) {
      return ReissueOutcome.expired;
    }

    try {
      await _tokens.setAccessToken(accessToken);
      await _tokens.setRefreshToken(newRefreshToken);
      return ReissueOutcome.success;
    } catch (e) {
      // 둘 중 하나만 저장되면 새 AT + 회전 전 RT가 남는다 → 전부 지우고 재로그인.
      debugPrint('token save failed after reissue: $e');
      await _tokens.clearTokens();
      return ReissueOutcome.expired;
    }
  }
}
