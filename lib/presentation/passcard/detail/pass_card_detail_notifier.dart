import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/util/result.dart';
import '../../../core/widgets/toast/haphap_toast_trigger.dart';
import '../../../core/widgets/toast/haphap_toast_visuals.dart';
import '../../../data/model/passcard/pass_card_model.dart';
import '../../mypage/mypage_riverpod.dart';

/// Android `PassCardDetailContract.State`에 대응 (+ 전형 칩).
class PassCardDetailState {
  const PassCardDetailState({
    this.card,
    this.selectedRegistrationId,
    this.isInitialLoading = true,
    this.isCardLoading = false,
    this.isError = false,
    this.isBackgroundLoaded = false,
    this.isLogoLoaded = false,
  });

  final PassCardDetailModel? card;
  final int? selectedRegistrationId;
  final bool isInitialLoading;
  final bool isCardLoading;
  final bool isError;
  final bool isBackgroundLoaded;
  final bool isLogoLoaded;

  bool get isSaveEnabled =>
      card != null && isBackgroundLoaded && isLogoLoaded && !isCardLoading;

  bool get showsStageChips => card?.stages.isNotEmpty ?? false;

  PassCardDetailState copyWith({
    PassCardDetailModel? card,
    int? selectedRegistrationId,
    bool? isInitialLoading,
    bool? isCardLoading,
    bool? isError,
    bool? isBackgroundLoaded,
    bool? isLogoLoaded,
  }) {
    return PassCardDetailState(
      card: card ?? this.card,
      selectedRegistrationId:
          selectedRegistrationId ?? this.selectedRegistrationId,
      isInitialLoading: isInitialLoading ?? this.isInitialLoading,
      isCardLoading: isCardLoading ?? this.isCardLoading,
      isError: isError ?? this.isError,
      isBackgroundLoaded: isBackgroundLoaded ?? this.isBackgroundLoaded,
      isLogoLoaded: isLogoLoaded ?? this.isLogoLoaded,
    );
  }
}

const _confirmAttempts = 3;
const _confirmRetryDelay = Duration(seconds: 1);

/// 열 카드 id와, 보관함에서 들어와 "전형 순서상 첫 전형"을 기본 선택할지.
typedef PassCardDetailArgs = ({int registrationId, bool selectFirstStage});

/// Android `PassCardDetailViewModel.kt`에 대응.
/// 카드 배경·로고가 모두 보이면 확인 완료(PATCH confirm)를 보낸다.
class PassCardDetailNotifier
    extends AutoDisposeFamilyNotifier<PassCardDetailState, PassCardDetailArgs> {
  var _request = 0;
  final _confirmed = <int>{};
  var _disposed = false;

  @override
  PassCardDetailState build(PassCardDetailArgs arg) {
    ref.onDispose(() => _disposed = true);
    Future.microtask(
      () => _fetch(arg.registrationId, selectFirst: arg.selectFirstStage),
    );
    return PassCardDetailState(selectedRegistrationId: arg.registrationId);
  }

  Future<void> _fetch(int registrationId, {bool selectFirst = false}) async {
    final request = ++_request;
    final result = await ref
        .read(passCardRepositoryProvider)
        .getPassCardDetail(registrationId);
    if (_disposed || request != _request) return;

    switch (result) {
      case Ok(:final value):
        final first = value.stages.isEmpty ? null : value.stages.first;
        if (selectFirst && first != null && first.registrationId != value.id) {
          state = state.copyWith(selectedRegistrationId: first.registrationId);
          await _fetch(first.registrationId);
          return;
        }
        state = PassCardDetailState(
          card: value,
          selectedRegistrationId: value.id,
          isInitialLoading: false,
        );
      case Err():
        final card = state.card;
        if (card != null) {
          // 다른 전형 카드를 못 불러오면 보던 카드와 칩으로 되돌린다.
          state = state.copyWith(
            selectedRegistrationId: card.id,
            isCardLoading: false,
          );
          showHapHapToast(
            const HapHapToastVisuals(
              message: '합격카드를 불러오지 못했어요. 다시 시도해주세요.',
              isAlarm: false,
            ),
          );
        } else {
          state = state.copyWith(isInitialLoading: false, isError: true);
        }
    }
  }

  /// 이미 고른 칩을 다시 누르면 그대로 둔다.
  void onStageClick(int registrationId) {
    if (registrationId == state.selectedRegistrationId) return;
    state = state.copyWith(
      selectedRegistrationId: registrationId,
      isCardLoading: true,
      isBackgroundLoaded: false,
      isLogoLoaded: false,
    );
    _fetch(registrationId);
  }

  void onBackgroundLoaded(int cardId) {
    if (_disposed ||
        state.card?.id != cardId ||
        state.isCardLoading ||
        state.isBackgroundLoaded) {
      return;
    }
    state = state.copyWith(isBackgroundLoaded: true);
    _confirm();
  }

  void onLogoLoaded(int cardId) {
    if (_disposed ||
        state.card?.id != cardId ||
        state.isCardLoading ||
        state.isLogoLoaded) {
      return;
    }
    state = state.copyWith(isLogoLoaded: true);
    _confirm();
  }

  Future<void> _confirm() async {
    final card = state.card;
    if (card == null ||
        state.isCardLoading ||
        !state.isBackgroundLoaded ||
        !state.isLogoLoaded ||
        !_confirmed.add(card.id)) {
      return;
    }
    // 멱등 API라 일시 오류면 몇 번 더 보낸다.
    for (var attempt = 0; attempt < _confirmAttempts; attempt++) {
      if (attempt > 0) await Future<void>.delayed(_confirmRetryDelay);
      if (_disposed) return;
      final result = await ref
          .read(passCardRepositoryProvider)
          .patchPassCardConfirm(card.id);
      if (result is Ok) return;
    }
    _confirmed.remove(card.id);
  }
}

final passCardDetailProvider = NotifierProvider.autoDispose
    .family<PassCardDetailNotifier, PassCardDetailState, PassCardDetailArgs>(
      PassCardDetailNotifier.new,
    );
