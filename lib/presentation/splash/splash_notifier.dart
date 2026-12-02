import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/fcm/haphap_notification.dart';
import '../../core/network/network_riverpod.dart';
import '../../core/network/token_reissuer.dart';
import '../../core/util/result.dart';
import '../mypage/mypage_riverpod.dart';

const _minSplashDelay = Duration(milliseconds: 2000);

/// 만료 직전 토큰으로 홈에 들어가자마자 401이 나는 것을 막는 여유 시간.
const _expiryMargin = Duration(seconds: 30);

class SplashState {
  const SplashState({
    this.isLoggedIn,
    this.registrationId,
    this.openPassCardStorage = false,
  });

  /// null이면 아직 확인 중.
  final bool? isLoggedIn;
  final int? registrationId;
  final bool openPassCardStorage;
}

/// 화면설계서 '스플래시' — 앱 실행 시 2초 노출하고 그 사이 토큰을 확인한다.
/// - Access Token이 유효하면 홈
/// - 만료됐으면 Refresh Token으로 재발급 후 홈
/// - Refresh Token이 없거나 만료(재발급 401)면 로그인
/// 네트워크 오류 등으로 재발급 결과를 알 수 없으면 토큰을 지우지 않고 홈으로
/// 보낸다(이후 요청에서 TokenAuthenticator가 같은 규칙으로 다시 처리).
/// 재발급은 [TokenReissuer]를 거쳐 일반 API의 재발급과 겹치지 않는다.
class SplashNotifier extends AutoDisposeNotifier<SplashState> {
  bool _disposed = false;

  @override
  SplashState build() {
    ref.onDispose(() => _disposed = true);
    _checkLoginState();
    return const SplashState();
  }

  Future<void> _checkLoginState() async {
    var startup = const SplashState(isLoggedIn: false);
    final minimumDelay = Future<void>.delayed(_minSplashDelay);
    try {
      startup = await _resolveStartup();
    } catch (e) {
      // 토큰 확인이 실패해도 스플래시에 멈춰 있으면 안 되니 로그인으로 보낸다.
      debugPrint('스플래시 토큰 확인 실패: $e');
    }
    await minimumDelay;
    // 그 사이 세션 만료로 앱이 재시작됐으면 이 화면은 이미 사라졌다.
    if (_disposed) return;
    state = startup;
  }

  Future<SplashState> _resolveStartup() async {
    final loggedIn = await _resolveLoginState();
    if (!loggedIn) return const SplashState(isLoggedIn: false);
    const home = SplashState(isLoggedIn: true);
    if (_disposed || pendingNotification.value != null) return home;

    try {
      return await _resolvePassCard().timeout(
        const Duration(seconds: 4),
        onTimeout: () => home,
      );
    } catch (_) {
      return home;
    }
  }

  Future<SplashState> _resolvePassCard() async {
    const home = SplashState(isLoggedIn: true);
    final result = await ref
        .read(passCardRepositoryProvider)
        .getUnconfirmedPassCards();
    if (result case Ok(:final value)) {
      final cutoff = DateTime.now().subtract(const Duration(days: 7));
      final unconfirmed = value.where((card) => !card.confirmed).toList();
      unconfirmed.sort((a, b) => b.approvedAt.compareTo(a.approvedAt));
      if (unconfirmed.isNotEmpty) {
        final newest = unconfirmed.first;
        return newest.approvedAt.isBefore(cutoff)
            ? const SplashState(isLoggedIn: true, openPassCardStorage: true)
            : SplashState(
                isLoggedIn: true,
                registrationId: newest.registrationId,
              );
      }
    }
    return home;
  }

  Future<bool> _resolveLoginState() async {
    final tokens = ref.read(localTokenDataSourceProvider);
    final accessToken = await tokens.getAccessToken();
    final refreshToken = await tokens.getRefreshToken();

    // Refresh Token이 없으면 로그인 화면(화면설계서). AT만 남은 상태는 지운다.
    if (refreshToken == null || refreshToken.isEmpty) {
      if (accessToken != null && accessToken.isNotEmpty) {
        await tokens.clearTokens();
      }
      return false;
    }
    if (accessToken != null &&
        accessToken.isNotEmpty &&
        !isJwtExpired(accessToken, DateTime.now())) {
      return true;
    }
    final hasAccess = accessToken != null && accessToken.isNotEmpty;
    return switch (await ref.read(tokenReissuerProvider).reissue()) {
      ReissueOutcome.success => true,
      // 결과를 모를 때는 기존 AT가 있어야 홈에서 이후 401 → 재발급으로 복구된다.
      // AT가 없으면 복구 경로가 없으니 로그인으로 보낸다.
      ReissueOutcome.unknown => hasAccess,
      ReissueOutcome.expired || ReissueOutcome.superseded => false,
    };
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
