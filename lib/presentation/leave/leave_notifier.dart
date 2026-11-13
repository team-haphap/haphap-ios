import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kakao_flutter_sdk_user/kakao_flutter_sdk_user.dart';

import '../../core/util/result.dart';
import '../../core/widgets/toast/haphap_toast_trigger.dart';
import '../../core/widgets/toast/haphap_toast_visuals.dart';
import '../mypage/mypage_riverpod.dart';
import 'type/leave_reason_type.dart';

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
  @override
  LeaveState build() => const LeaveState();

  /// Android `snapshotFlow { etcReasonState.text.isBlank() }`에 대응.
  void onEtcReasonChanged(String text) {
    final isBlank = text.trim().isEmpty;
    if (isBlank != state.isEtcReasonBlank) {
      state = state.copyWith(isEtcReasonBlank: isBlank);
    }
  }

  void onReasonClick(LeaveReasonType reason) {
    state = state.copyWith(
      selectedReason: () => state.selectedReason == reason ? null : reason,
    );
  }

  Future<void> onLeaveClick(String etcReasonText) async {
    if (!state.isButtonEnabled) return;
    final reason = state.selectedReason;
    if (reason == null) return;

    state = state.copyWith(isLoading: true);

    final result = await ref
        .read(myPageRepositoryProvider)
        .deleteMember(
          reason.serverValue,
          reason == LeaveReasonType.etc ? etcReasonText.trim() : null,
        );

    switch (result) {
      case Ok():
        await _unlinkKakao();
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

/// 탈퇴한 카카오 사용자의 앱 연결을 끊는다.
///
/// 연결이 남아 있으면 같은 계정으로 다시 가입할 때 카카오 동의 화면이
/// 뜨지 않고 바로 진행돼, 신규 가입인데 약관 동의를 건너뛴 것처럼 보인다
/// (QA SIGN002). 애플 사용자거나 서버가 이미 끊었으면 실패하는데, 탈퇴
/// 자체는 끝났으므로 무시한다.
Future<void> _unlinkKakao() async {
  try {
    await UserApi.instance.unlink();
  } catch (e) {
    debugPrint('카카오 연결 끊기 생략: $e');
  }
}

final leaveProvider = AutoDisposeNotifierProvider<LeaveNotifier, LeaveState>(
  LeaveNotifier.new,
);
