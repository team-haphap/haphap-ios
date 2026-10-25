import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/ui_state.dart';
import '../../core/util/result.dart';
import '../../data/model/mypage/mypage_model.dart';
import 'mypage_riverpod.dart';

/// Android `MyPageContract.State`에 대응.
class MyPageState {
  const MyPageState({
    this.profileUrl = '',
    this.nameText = '',
    this.nickNameText = '',
    this.emailText = '',
    this.myPageUiState = const UiStateIdle(),
  });

  final String profileUrl;
  final String nameText;
  final String nickNameText;
  final String emailText;
  final UiState<MyPageModel> myPageUiState;

  MyPageState copyWith({
    String? profileUrl,
    String? nameText,
    String? nickNameText,
    String? emailText,
    UiState<MyPageModel>? myPageUiState,
  }) {
    return MyPageState(
      profileUrl: profileUrl ?? this.profileUrl,
      nameText: nameText ?? this.nameText,
      nickNameText: nickNameText ?? this.nickNameText,
      emailText: emailText ?? this.emailText,
      myPageUiState: myPageUiState ?? this.myPageUiState,
    );
  }
}

/// Android `MyPageViewModel.kt`에 대응.
class MyPageNotifier extends AutoDisposeNotifier<MyPageState> {
  @override
  MyPageState build() {
    Future.microtask(getMyPage);
    return const MyPageState();
  }

  Future<void> getMyPage() async {
    state = state.copyWith(myPageUiState: const UiStateLoading());

    final result = await ref.read(myPageRepositoryProvider).getMyPage();

    switch (result) {
      case Ok(:final value):
        state = state.copyWith(
          myPageUiState: UiStateSuccess(value),
          profileUrl: value.profileImageUrl,
          nameText: value.name,
          nickNameText: value.anonymousName,
          emailText: value.email,
        );
      case Err(:final error):
        state = state.copyWith(
          myPageUiState: UiStateFailure(error.toString()),
        );
    }
  }
}
