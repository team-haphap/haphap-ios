import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/util/kakao_sdk_logout.dart';
import '../../core/util/result.dart';
import '../../core/widgets/toast/haphap_toast_trigger.dart';
import '../../core/widgets/toast/haphap_toast_visuals.dart';
import '../mypage/mypage_riverpod.dart';

/// Android `SettingUiState`에 대응.
enum SettingUiState { idle, loading, success }

/// Android `SettingContract.State`에 대응.
///
/// `SideEffect.NavigateToLogin`은 [isLoggedOut]으로 state에 실어 보낸다.
/// `NavigateToMyPage`/`NavigateToLeave`는 화면 이동뿐이라 page가 직접 처리한다.
class SettingState {
  const SettingState({
    this.settingUiState = SettingUiState.idle,
    this.isLogoutDialogVisible = false,
    this.isLoggedOut = false,
  });

  final SettingUiState settingUiState;
  final bool isLogoutDialogVisible;
  final bool isLoggedOut;

  SettingState copyWith({
    SettingUiState? settingUiState,
    bool? isLogoutDialogVisible,
    bool? isLoggedOut,
  }) {
    return SettingState(
      settingUiState: settingUiState ?? this.settingUiState,
      isLogoutDialogVisible:
          isLogoutDialogVisible ?? this.isLogoutDialogVisible,
      isLoggedOut: isLoggedOut ?? this.isLoggedOut,
    );
  }
}

/// Android `SettingViewModel.kt`에 대응.
class SettingNotifier extends AutoDisposeNotifier<SettingState> {
  bool _disposed = false;

  @override
  SettingState build() {
    ref.onDispose(() => _disposed = true);
    return const SettingState();
  }

  void onLogoutClick() {
    if (_disposed || state.settingUiState != SettingUiState.idle) return;
    state = state.copyWith(isLogoutDialogVisible: true);
  }

  void onLogoutDialogDismiss() {
    state = state.copyWith(isLogoutDialogVisible: false);
  }

  Future<void> onLogoutConfirm() async {
    if (_disposed || state.settingUiState != SettingUiState.idle) return;
    state = state.copyWith(
      isLogoutDialogVisible: false,
      settingUiState: SettingUiState.loading,
    );

    final result = await ref.read(myPageRepositoryProvider).postLogout();
    if (_disposed) return;
    switch (result) {
      case Ok():
        unawaited(logoutKakaoSdk());
        state = state.copyWith(
          settingUiState: SettingUiState.success,
          isLoggedOut: true,
        );
      case Err():
        state = state.copyWith(settingUiState: SettingUiState.idle);
        showHapHapToast(
          const HapHapToastVisuals(
            message: '로그아웃하지 못했어요. 다시 시도해주세요.',
            isAlarm: false,
          ),
        );
    }
  }
}

final settingProvider =
    AutoDisposeNotifierProvider<SettingNotifier, SettingState>(
      SettingNotifier.new,
    );
