import 'dart:async';

import 'package:flutter/widgets.dart' show StringCharacters;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/util/kakao_sdk_logout.dart';
import '../../core/util/result.dart';
import '../../core/widgets/toast/haphap_toast_trigger.dart';
import '../../core/widgets/toast/haphap_toast_visuals.dart';
import '../mypage/mypage_riverpod.dart';
import 'type/leave_reason_type.dart';
import 'widgets/leave_check_item.dart' show etcReasonMaxLength;

/// Android `LeaveContract.State`에 대응.
///
/// `SideEffect.NavigateToLeaveComplete`는 [isLeaveCompleted]로 state에 실어
/// 보낸다. `NavigateToSetting`은 화면 이동뿐이라 page가 직접 처리한다.
class LeaveState {
  const LeaveState({
    this.selectedReason,
    this.isEtcReasonBlank = true,
    this.isLoading = false,
    this.isLeaveCompleted = false,
  });

  final LeaveReasonType? selectedReason;
  final bool isEtcReasonBlank;
  final bool isLoading;
  final bool isLeaveCompleted;

  bool get isButtonEnabled =>
      !isLoading &&
      switch (selectedReason) {
        null => false,
        LeaveReasonType.etc => !isEtcReasonBlank,
        _ => true,
      };

  LeaveState copyWith({
    LeaveReasonType? Function()? selectedReason,
    bool? isEtcReasonBlank,
    bool? isLoading,
    bool? isLeaveCompleted,
  }) {
    return LeaveState(
      selectedReason: selectedReason != null
          ? selectedReason()
          : this.selectedReason,
      isEtcReasonBlank: isEtcReasonBlank ?? this.isEtcReasonBlank,
      isLoading: isLoading ?? this.isLoading,
      isLeaveCompleted: isLeaveCompleted ?? this.isLeaveCompleted,
    );
  }
}

/// Android `LeaveViewModel.kt`에 대응.
class LeaveNotifier extends AutoDisposeNotifier<LeaveState> {
  bool _disposed = false;

  @override
  LeaveState build() {
    ref.onDispose(() => _disposed = true);
    return const LeaveState();
  }

  /// Android `snapshotFlow { etcReasonState.text.isBlank() }`에 대응.
  void onEtcReasonChanged(String text) {
    if (_disposed || state.isLoading) return;
    final isBlank = text.trim().isEmpty;
    if (isBlank != state.isEtcReasonBlank) {
      state = state.copyWith(isEtcReasonBlank: isBlank);
    }
  }

  void onReasonClick(LeaveReasonType reason) {
    if (_disposed || state.isLoading || state.isLeaveCompleted) return;
    state = state.copyWith(
      selectedReason: () => state.selectedReason == reason ? null : reason,
    );
  }

  Future<void> onLeaveClick(String etcReasonText) async {
    if (_disposed || state.isLeaveCompleted || !state.isButtonEnabled) return;
    if (state.selectedReason == LeaveReasonType.etc &&
        etcReasonText.trim().isEmpty) {
      return;
    }
    final reason = state.selectedReason;
    if (reason == null) return;

    state = state.copyWith(isLoading: true);

    final result = await ref
        .read(myPageRepositoryProvider)
        .deleteMember(
          reason.serverValue,
          reason == LeaveReasonType.etc ? _limitEtcReason(etcReasonText) : null,
        );

    if (_disposed) return;
    switch (result) {
      case Ok():
        unawaited(logoutKakaoSdk());
        state = state.copyWith(isLeaveCompleted: true);
      case Err():
        state = state.copyWith(isLoading: false);
        showHapHapToast(
          const HapHapToastVisuals(
            message: '회원탈퇴에 실패했어요. 다시 시도해주세요.',
            isAlarm: false,
          ),
        );
    }
  }
}

/// 한글 조합 중(입력란 formatter가 잠시 150자 초과를 허용하는 순간)에 탈퇴하기를
/// 눌러도 서버에는 150자까지만 보낸다.
String _limitEtcReason(String text) =>
    text.trim().characters.take(etcReasonMaxLength).toString();

final leaveProvider = AutoDisposeNotifierProvider<LeaveNotifier, LeaveState>(
  LeaveNotifier.new,
);
