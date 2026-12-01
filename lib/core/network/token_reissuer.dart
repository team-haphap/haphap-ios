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

  /// 기다리는 사이 로그아웃·재로그인으로 토큰이 바뀌었다. 이 결과는 버렸고
  /// 지금 세션(새 토큰)은 건드리지 않았다 — 세션 만료 알림을 보내면 안 된다.
  superseded,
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

  /// 재발급으로 바뀐 AT 기록(이전 AT → 새 AT). 같은 세션에서 이어진 토큰인지
  /// 판단할 때만 쓴다 — 로그아웃 후 다른 계정으로 로그인해 생긴 AT는 여기 없다.
  final Map<String, String> _rotations = {};
  static const _maxRotations = 20;

  /// [accessToken]이 재발급으로 이어져 지금 [currentAccessToken]이 됐는지.
  /// 다른 세션(재로그인)의 토큰이면 false — 이전 계정 요청을 새 계정으로 다시
  /// 보내면 안 된다.
  bool isSameSession(String accessToken, String currentAccessToken) {
    var token = accessToken;
    for (var i = 0; i <= _maxRotations; i++) {
      if (token == currentAccessToken) return true;
      final next = _rotations[token];
      if (next == null) return false;
      token = next;
    }
    return false;
  }

  /// 진행 중인 재발급이 있으면 끝날 때까지 기다린다(저장·기록까지 마친 뒤).
  Future<void> settled() async {
    final inFlight = _inFlight;
    if (inFlight != null) await inFlight;
  }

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
      // 지울 세션이 없다. 여기서 clearTokens를 부르면 그 사이 저장된 새 로그인을
      // 지울 수 있으므로 결과만 돌려준다.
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
        return await _tokens.clearTokensIf(refreshToken)
            ? ReissueOutcome.expired
            : ReissueOutcome.superseded;
      }
      debugPrint('token reissue failed (tokens kept): $e');
      return ReissueOutcome.unknown;
    } catch (e) {
      debugPrint('token reissue failed (tokens kept): $e');
      return ReissueOutcome.unknown;
    }

    // 응답을 기다리는 사이 로그아웃·탈퇴·재로그인으로 토큰이 바뀌었으면
    // 늦게 온 결과로 덮어쓰지 않는다(확인과 저장은 저장소에서 한 번에 처리).
    final previousAccessToken = await _tokens.getAccessToken();
    try {
      final replaced = await _tokens.replaceTokensIf(
        refreshToken,
        accessToken: accessToken,
        refreshToken: newRefreshToken,
      );
      if (!replaced) return ReissueOutcome.superseded;
      if (previousAccessToken != null && previousAccessToken.isNotEmpty) {
        if (_rotations.length >= _maxRotations) _rotations.clear();
        _rotations[previousAccessToken] = accessToken;
      }
      return ReissueOutcome.success;
    } catch (e) {
      // 저장이 일부만 됐으면 저장소가 두 토큰을 모두 지웠다 → 재로그인.
      debugPrint('token save failed after reissue: $e');
      return ReissueOutcome.expired;
    }
  }
}
