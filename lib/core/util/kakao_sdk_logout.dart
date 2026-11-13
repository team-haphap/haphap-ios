import 'package:flutter/foundation.dart';
import 'package:kakao_flutter_sdk_user/kakao_flutter_sdk_user.dart';

/// 진행 중인 카카오 SDK 로그아웃. 끝나기 전에 새 카카오 로그인을 시작하면
/// SDK 로그아웃의 `finally`가 새로 저장된 토큰까지 지우므로, 로그인 쪽에서
/// [awaitPendingKakaoLogout]으로 끝나길 기다린다.
Future<void>? _pendingLogout;

/// HapHap에서 로그아웃/탈퇴할 때 카카오 SDK에 남은 토큰도 지운다.
///
/// 지우지 않으면 다음에 "카카오로 시작하기"를 눌렀을 때 계정 확인 없이 이전
/// 카카오 계정으로 바로 로그인돼서, 다른 방식(애플)으로 들어가거나 계정을
/// 바꾸기 어렵다. 카카오로 로그인한 적이 없거나(애플) 이미 만료됐으면 실패하는데,
/// HapHap 로그아웃 자체에는 영향이 없으니 무시한다.
///
/// 화면 전환을 막지 않도록 호출부는 기다리지 않는다(`unawaited`).
Future<void> logoutKakaoSdk() {
  // 이미 진행 중인 정리가 있으면 새로 요청하지 않고 그걸 돌려준다 — 새 요청이
  // 먼저 끝나 대기 표시가 풀린 뒤에 이전 요청이 새 토큰을 지우지 않게.
  final inFlight = _pendingLogout;
  if (inFlight != null) return inFlight;
  final logout = UserApi.instance.logout().then<void>(
    (_) {},
    onError: (Object e) => debugPrint('카카오 SDK 로그아웃 건너뜀: $e'),
  );
  final pending = logout.whenComplete(() {
    if (identical(_pendingLogout, logout)) _pendingLogout = null;
  });
  _pendingLogout = logout;
  return pending;
}

/// 진행 중인 카카오 SDK 로그아웃이 있으면 실제로 끝날 때까지 기다린다.
Future<void> awaitPendingKakaoLogout() async {
  final pending = _pendingLogout;
  if (pending != null) await pending;
}
