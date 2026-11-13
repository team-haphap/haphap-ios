import 'dart:async' show TimeoutException;
import 'dart:io' show SocketException;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kakao_flutter_sdk_user/kakao_flutter_sdk_user.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../core/fcm/fcm_riverpod.dart';
import '../../core/util/kakao_sdk_logout.dart';
import '../../core/util/result.dart';
import '../../core/widgets/toast/haphap_toast_trigger.dart';
import '../../core/widgets/toast/haphap_toast_visuals.dart';
import 'login_riverpod.dart';

// iOS 디자인(로그인 섹션)의 실패 토스트 문구.
const _loginFailureMessage = '로그인에 실패했어요. 다시 시도해주세요.';
const _signUpFailureMessage = '가입을 완료하지 못했어요. 다시 시도해주세요.';
const _alreadyRegisteredMessage = '이미 가입된 계정이 있어요.';

/// 신규 가입 시 필수 동의항목(이메일/이름)을 거부해 가입이 안 된 경우의 서버 code.
const _signUpFailureCodes = {'EMAIL_REQUIRED', 'NAME_REQUIRED'};
const _httpConflict = 409;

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
  LoginState build() => const LoginState();

  Future<void> loginWithKakao() async {
    if (state.loginUiState is LoginUiStateLoading) return;
    state = state.copyWith(loginUiState: const LoginUiStateLoading());

    try {
      // 직전 로그아웃의 카카오 SDK 정리가 끝나기 전에 로그인하면 새 토큰이
      // 지워지므로, 끝날 때까지 기다린 뒤 시작한다.
      await awaitPendingKakaoLogout();
      final kakaoToken = await _issueKakaoAccessToken();
      final result = await ref
          .read(authRepositoryProvider)
          .postKakaoLogin(kakaoToken.accessToken);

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
    } on _KakaoLoginCancelled {
      state = state.copyWith(loginUiState: const LoginUiStateIdle());
    } on _KakaoLoginNetworkError {
      _onLoginFailure();
    } catch (e) {
      debugPrint('카카오 로그인 실패: $e');
      _onLoginFailure();
    }
  }

  /// iOS 전용 애플 로그인. 애플 인증 → `POST /api/v1/auth/apple` 뒤로는
  /// 카카오와 같은 흐름(디바이스 등록 → 가입완료/홈 이동)을 탄다.
  Future<void> loginWithApple() async {
    if (state.loginUiState is LoginUiStateLoading) return;
    state = state.copyWith(loginUiState: const LoginUiStateLoading());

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
    // 실패 직전엔 로딩 스피너가 떠 있어서 로그인 버튼(ToastBottomInset)이
    // 화면에 없다. 바로 띄우면 버튼 높이를 모른 채 토스트가 버튼을 덮으므로,
    // 버튼이 다시 그려진 다음 프레임에 띄운다.
    SchedulerBinding.instance
      ..addPostFrameCallback(
        (_) => showHapHapToast(
          HapHapToastVisuals(message: message, isAlarm: false),
        ),
      )
      ..scheduleFrame();
  }

  /// 서버 실패 응답(`FailureResponse`의 status/code)으로 토스트 문구를 고른다.
  /// - 필수 동의항목 미동의(400 EMAIL_REQUIRED / NAME_REQUIRED) → 가입 실패
  /// - 이미 다른 방식으로 가입된 계정(409) → 이미 가입된 계정
  /// - 그 외 → 로그인 실패
  String _failureMessageOf(Object error) {
    if (error is! DioException) return _loginFailureMessage;
    final response = error.response;
    if (response?.statusCode == _httpConflict) return _alreadyRegisteredMessage;
    final data = response?.data;
    final code = data is Map ? data['code'] : null;
    if (_signUpFailureCodes.contains(code)) return _signUpFailureMessage;
    return _loginFailureMessage;
  }

  Future<OAuthToken> _issueKakaoAccessToken() async {
    final installed = await isKakaoTalkInstalled();
    if (!installed) {
      return _loginWithKakaoAccount();
    }
    try {
      return await UserApi.instance.loginWithKakaoTalk();
    } catch (e) {
      if (_isCancelledByUser(e)) throw const _KakaoLoginCancelled();
      if (_isNetworkError(e)) throw const _KakaoLoginNetworkError();
      // 카카오톡 앱전환 로그인이 취소/네트워크 오류가 아닌 다른 이유로
      // 실패한 경우에만 브라우저 계정 로그인으로 폴백한다.
      return _loginWithKakaoAccount();
    }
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
