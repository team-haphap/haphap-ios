import 'dart:async' show Timer, TimeoutException;
import 'dart:io' show InternetAddress, SocketException;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kakao_flutter_sdk_user/kakao_flutter_sdk_user.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../core/fcm/fcm_riverpod.dart';
import '../../core/util/result.dart';
import '../../core/widgets/toast/haphap_toast_trigger.dart';
import '../../core/widgets/toast/haphap_toast_visuals.dart';
import 'login_riverpod.dart';

// iOS 디자인(로그인 섹션)의 실패 토스트 문구.
const _loginFailureMessage = '로그인에 실패했어요. 다시 시도해주세요.';
const _signUpFailureMessage = '가입을 완료하지 못했어요. 다시 시도해주세요.';
const _alreadyRegisteredMessage = '이미 가입된 계정이 있어요.';
const _withdrawalInProgressMessage = '탈퇴 처리 중인 계정이에요. 잠시 후 다시 시도해주세요.';

/// 신규 가입 시 필수 동의항목(이메일/이름)을 거부해 가입이 안 된 경우의 서버 code.
const _signUpFailureCodes = {'EMAIL_REQUIRED', 'NAME_REQUIRED'};
const _httpConflict = 409;

/// 탈퇴 직후 소셜 연동 해제가 끝나기 전에 같은 계정으로 로그인한 경우(403).
const _withdrawalInProgressCode = 'WITHDRAWAL_IN_PROGRESS';

/// 로그인 전 네트워크 확인에 쓰는 카카오 인증 서버 호스트와 제한 시간.
const _networkProbeHost = 'kauth.kakao.com';
const _networkProbeTimeout = Duration(seconds: 3);

/// 카카오톡에서 앱으로 돌아온 뒤 로딩을 풀기 전까지 SDK 콜백을 기다리는 시간.
/// 이 시간이 지나도 시도 자체는 버리지 않으므로, 콜백이 늦게 오면 로그인은
/// 그대로 이어진다.
const _kakaoTalkReturnGrace = Duration(seconds: 3);

/// Android `LoginContract.kt`에 대응.
sealed class LoginUiState {
  const LoginUiState();
}

class LoginUiStateIdle extends LoginUiState {
  const LoginUiStateIdle();
}

class LoginUiStateLoading extends LoginUiState {
  const LoginUiStateLoading();
}

class LoginUiStateSuccess extends LoginUiState {
  const LoginUiStateSuccess();
}

class LoginUiStateFailure extends LoginUiState {
  const LoginUiStateFailure();
}

/// Android `LoginContract.State`에 대응.
///
/// `SideEffect.NavigateToSignUpComplete`/`NavigateToHome`은 별도 채널 대신
/// [userName]/[isNewUser] 필드로 state에 실어 보낸다 — `loginUiState`가
/// [LoginUiStateSuccess]로 바뀔 때 `ref.listen`에서 이 값을 읽어 한 번만
/// 내비게이션하면 된다. `OnShowToast`는 전역 [showHapHapToast]를 바로 호출한다.
class LoginState {
  const LoginState({
    this.loginUiState = const LoginUiStateIdle(),
    this.userName,
    this.isNewUser = false,
  });

  final LoginUiState loginUiState;
  final String? userName;
  final bool isNewUser;

  LoginState copyWith({
    LoginUiState? loginUiState,
    String? userName,
    bool? isNewUser,
  }) {
    return LoginState(
      loginUiState: loginUiState ?? this.loginUiState,
      userName: userName ?? this.userName,
      isNewUser: isNewUser ?? this.isNewUser,
    );
  }
}

/// 안드로이드 앱(`KakaoLoginManager`)과 동일한 정책으로 카카오 SDK
/// 로그인을 처리한다:
/// - 카카오톡 앱전환 로그인은 "취소"/"네트워크 오류"가 아닌 다른 에러일
///   때만 브라우저 계정 로그인으로 폴백한다.
/// - 취소는 조용히 Idle로 돌아가고, 네트워크 오류/기타 실패는 Failure로
///   바꾼 뒤 "로그인에 실패했어요" 토스트를 띄운다(Android
///   `onKakaoLoginCancel`/`onKakaoLoginFailure`).
class LoginNotifier extends Notifier<LoginState> {
  @override
  LoginState build() {
    ref.onDispose(() {
      _returnTimer?.cancel();
      // 폐기된 뒤 늦게 끝난 시도가 state를 건드리지 않게 무효화한다.
      _kakaoAttempt++;
    });
    return const LoginState();
  }

  /// 카카오 로그인 시도 번호. 새 로그인을 시작하면(애플 포함) 이전 시도는
  /// 무효가 되고, 그 시도의 늦은 결과는 무시한다.
  int _kakaoAttempt = 0;

  /// 복귀 후 응답이 없어 로딩을 풀어 준 시도. 늦게 온 성공은 받아들이지만
  /// 실패 토스트를 다시 띄우거나 브라우저 로그인으로 폴백하지는 않는다.
  int? _releasedAttempt;

  Timer? _returnTimer;

  /// 카카오톡 앱전환 로그인 결과를 기다리는 중인지.
  bool _awaitingKakaoTalk = false;

  /// 기다리는 동안 앱이 백그라운드(카카오톡)로 나갔다 왔는지.
  bool _leftForKakaoTalk = false;

  /// 앱이 백그라운드로 나갈 때 `LoginPage`가 호출한다.
  void onAppPaused() {
    if (_awaitingKakaoTalk) _leftForKakaoTalk = true;
  }

  /// 앱이 다시 앞으로 올 때 `LoginPage`가 호출한다.
  ///
  /// 오프라인 등으로 카카오톡이 멈춰 사용자가 직접 돌아오면 SDK 콜백이
  /// 오지 않아 무한로딩에 빠진다(QA SIGN005/LOG004). 카카오톡에 갔다 돌아온
  /// 뒤 [_kakaoTalkReturnGrace] 안에 결과가 없으면 로딩을 풀고 실패 토스트를
  /// 띄워 다시 시도할 수 있게 한다.
  void onAppResumed() {
    if (!_awaitingKakaoTalk || !_leftForKakaoTalk) return;
    final attempt = _kakaoAttempt;
    _returnTimer?.cancel();
    _returnTimer = Timer(_kakaoTalkReturnGrace, () {
      if (!_awaitingKakaoTalk || attempt != _kakaoAttempt) return;
      _releasedAttempt = attempt;
      _onLoginFailure();
    });
  }

  Future<void> loginWithKakao() async {
    if (state.loginUiState is LoginUiStateLoading) return;
    state = state.copyWith(loginUiState: const LoginUiStateLoading());
    final attempt = ++_kakaoAttempt;
    bool isStale() => attempt != _kakaoAttempt;
    bool isReleased() => _releasedAttempt == attempt;

    try {
      await _ensureNetworkAvailable();
      final kakaoToken = await _issueKakaoAccessToken(attempt);
      if (isStale()) return;
      if (isReleased()) {
        // 로딩을 풀어 준 뒤에 콜백이 왔다 — 인증은 됐으니 로그인을 이어간다.
        _releasedAttempt = null;
        state = state.copyWith(loginUiState: const LoginUiStateLoading());
      }
      final result = await ref
          .read(authRepositoryProvider)
          .postKakaoLogin(kakaoToken.accessToken);
      if (isStale()) return;

      switch (result) {
        case Ok(:final value):
          await ref.read(alarmRepositoryProvider).registerDeviceId();
          if (isStale()) return;
          state = state.copyWith(
            loginUiState: const LoginUiStateSuccess(),
            userName: value.name,
            isNewUser: value.isNewUser,
          );
        case Err(:final error):
          _logFailure(error);
          _onLoginFailure(_failureMessageOf(error));
      }
    } on _KakaoLoginCancelled {
      if (isStale() || isReleased()) return;
      state = state.copyWith(loginUiState: const LoginUiStateIdle());
    } on _KakaoLoginNetworkError {
      if (isStale() || isReleased()) return;
      _onLoginFailure();
    } catch (e) {
      if (isStale() || isReleased()) return;
      debugPrint('카카오 로그인 실패: $e');
      _onLoginFailure();
    }
  }

  /// 오프라인이면 카카오톡으로 넘어가기 전에 바로 실패시킨다.
  /// 넘어간 뒤에는 카카오톡이 멈춰 앱이 결과를 받지 못한다.
  Future<void> _ensureNetworkAvailable() async {
    try {
      final result = await InternetAddress.lookup(
        _networkProbeHost,
      ).timeout(_networkProbeTimeout);
      if (result.isEmpty || result.first.rawAddress.isEmpty) {
        throw const _KakaoLoginNetworkError();
      }
    } on SocketException {
      throw const _KakaoLoginNetworkError();
    } on TimeoutException {
      throw const _KakaoLoginNetworkError();
    }
  }

  /// iOS 전용 애플 로그인. 애플 인증 → `POST /api/v1/auth/apple` 뒤로는
  /// 카카오와 같은 흐름(디바이스 등록 → 가입완료/홈 이동)을 탄다.
  Future<void> loginWithApple() async {
    if (state.loginUiState is LoginUiStateLoading) return;
    state = state.copyWith(loginUiState: const LoginUiStateLoading());
    // 응답 없이 풀어 둔 카카오 시도가 늦게 끝나 애플 로그인과 겹치지 않게 한다.
    _kakaoAttempt++;

    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );
      final identityToken = credential.identityToken;
      if (identityToken == null) {
        _onLoginFailure();
        return;
      }

      final result = await ref
          .read(authRepositoryProvider)
          .postAppleLogin(
            identityToken: identityToken,
            authorizationCode: credential.authorizationCode,
            name: _appleFullName(credential),
          );

      switch (result) {
        case Ok(:final value):
          await ref.read(alarmRepositoryProvider).registerDeviceId();
          state = state.copyWith(
            loginUiState: const LoginUiStateSuccess(),
            userName: value.name,
            isNewUser: value.isNewUser,
          );
        case Err(:final error):
          _logFailure(error);
          _onLoginFailure(_failureMessageOf(error));
      }
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        state = state.copyWith(loginUiState: const LoginUiStateIdle());
        return;
      }
      debugPrint('애플 로그인 실패: $e');
      _onLoginFailure();
    } catch (e) {
      debugPrint('애플 로그인 실패: $e');
      _onLoginFailure();
    }
  }

  /// 애플은 최초 로그인 때만 이름을 준다. 한국식으로 성+이름을 붙인다.
  String? _appleFullName(AuthorizationCredentialAppleID credential) {
    final name = [
      credential.familyName,
      credential.givenName,
    ].whereType<String>().join().trim();
    return name.isEmpty ? null : name;
  }

  void _onLoginFailure([String message = _loginFailureMessage]) {
    state = state.copyWith(loginUiState: const LoginUiStateFailure());
    showHapHapToast(HapHapToastVisuals(message: message, isAlarm: false));
  }

  /// 서버 실패 응답(`FailureResponse`의 status/code)으로 토스트 문구를 고른다.
  /// - 필수 동의항목 미동의(400 EMAIL_REQUIRED / NAME_REQUIRED) → 가입 실패
  /// - 이미 다른 방식으로 가입된 계정(409) → 이미 가입된 계정
  /// - 탈퇴 후 연동 해제 진행 중(403 WITHDRAWAL_IN_PROGRESS) → 잠시 후 재시도
  /// - 그 외 → 로그인 실패
  String _failureMessageOf(Object error) {
    if (error is! DioException) return _loginFailureMessage;
    final response = error.response;
    if (response?.statusCode == _httpConflict) return _alreadyRegisteredMessage;
    final data = response?.data;
    final code = data is Map ? data['code'] : null;
    if (code == _withdrawalInProgressCode) return _withdrawalInProgressMessage;
    if (_signUpFailureCodes.contains(code)) return _signUpFailureMessage;
    return _loginFailureMessage;
  }

  Future<OAuthToken> _issueKakaoAccessToken(int attempt) async {
    final installed = await isKakaoTalkInstalled();
    if (!installed) {
      return _loginWithKakaoAccount();
    }

    final OAuthToken token;
    _awaitingKakaoTalk = true;
    _leftForKakaoTalk = false;
    try {
      token = await UserApi.instance.loginWithKakaoTalk();
    } catch (e) {
      if (_isCancelledByUser(e)) throw const _KakaoLoginCancelled();
      if (_isNetworkError(e)) throw const _KakaoLoginNetworkError();
      // 카카오톡 앱전환 로그인이 취소/네트워크 오류가 아닌 다른 이유로
      // 실패한 경우에만 브라우저 계정 로그인으로 폴백한다.
      // 브라우저 로그인은 앱 안에서 뜨므로 복귀 감시를 먼저 끈다.
      _stopAwaitingKakaoTalk(attempt);
      // 이미 무효가 됐거나 로딩을 풀어 준 시도라면 사용자가 다른 행동을
      // 하는 중일 수 있으니 인증창을 새로 띄우지 않는다.
      if (attempt != _kakaoAttempt || _releasedAttempt == attempt) {
        throw const _KakaoLoginCancelled();
      }
      return _loginWithKakaoAccount();
    } finally {
      _stopAwaitingKakaoTalk(attempt);
    }
    return token;
  }

  /// 이미 버려진 시도가 늦게 끝나도 새 시도의 감시 상태를 건드리지 않는다.
  void _stopAwaitingKakaoTalk(int attempt) {
    if (attempt != _kakaoAttempt) return;
    _returnTimer?.cancel();
    _awaitingKakaoTalk = false;
    _leftForKakaoTalk = false;
  }

  Future<OAuthToken> _loginWithKakaoAccount() async {
    try {
      return await UserApi.instance.loginWithKakaoAccount();
    } catch (e) {
      if (_isCancelledByUser(e)) throw const _KakaoLoginCancelled();
      if (_isNetworkError(e)) throw const _KakaoLoginNetworkError();
      rethrow;
    }
  }

  bool _isCancelledByUser(Object error) {
    if (error is KakaoClientException) {
      return error.reason == ClientErrorCause.cancelled;
    }
    if (error is KakaoAuthException) {
      return error.error == AuthErrorCause.accessDenied;
    }
    return false;
  }

  bool _isNetworkError(Object error) {
    if (error is KakaoAuthException) {
      final description = error.errorDescription ?? '';
      return description.contains('ERR_INTERNET_DISCONNECTED') ||
          description.contains('ERR_NAME_NOT_RESOLVED') ||
          description.contains('ERR_CONNECTION_REFUSED') ||
          description.contains('ERR_NETWORK_CHANGED') ||
          description.contains('net::');
    }
    return error is SocketException || error is TimeoutException;
  }

  /// 백엔드가 보낸 실제 에러 본문(status/code/message)까지 콘솔에 남긴다.
  /// 사용자에겐 절대 노출하지 않고 개발자 디버깅용으로만 쓴다.
  void _logFailure(Object error) {
    if (error is DioException) {
      debugPrint(
        '로그인 실패: HTTP ${error.response?.statusCode} '
        'body=${error.response?.data}',
      );
    } else {
      debugPrint('로그인 실패: $error');
    }
  }
}

/// 사용자가 카카오 로그인 화면에서 취소했을 때.
class _KakaoLoginCancelled implements Exception {
  const _KakaoLoginCancelled();
}

/// 네트워크 문제(오프라인, DNS 실패, 타임아웃 등)로 카카오 로그인이 실패했을 때.
class _KakaoLoginNetworkError implements Exception {
  const _KakaoLoginNetworkError();
}
