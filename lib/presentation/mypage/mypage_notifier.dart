import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/util/result.dart';
import '../../data/model/mypage/mypage_summary_model.dart';
import 'mypage_riverpod.dart';

enum MyPageLoadState { loading, success, failure }

/// Android `MyPageContract.State`에 대응.
class MyPageState {
  const MyPageState({
    this.summary,
    this.summaryLoadState = MyPageLoadState.loading,
    this.applicationList = const [],
    this.applicationLoadState = MyPageLoadState.loading,
  });

  final MyPageSummaryModel? summary;
  final MyPageLoadState summaryLoadState;
  final List<MyRecentApplicationModel> applicationList;
  final MyPageLoadState applicationLoadState;

  bool get isLoading => summaryLoadState == MyPageLoadState.loading;

  bool get isApplicationLoading =>
      applicationLoadState == MyPageLoadState.loading;

  /// 요약을 한 번도 받지 못한 채 실패한 경우 — 에러 화면을 보여준다.
  bool get isError =>
      summary == null && summaryLoadState == MyPageLoadState.failure;

  MyPageState copyWith({
    MyPageSummaryModel? summary,
    MyPageLoadState? summaryLoadState,
    List<MyRecentApplicationModel>? applicationList,
    MyPageLoadState? applicationLoadState,
  }) {
    return MyPageState(
      summary: summary ?? this.summary,
      summaryLoadState: summaryLoadState ?? this.summaryLoadState,
      applicationList: applicationList ?? this.applicationList,
      applicationLoadState: applicationLoadState ?? this.applicationLoadState,
    );
  }
}

/// Android `MyPageViewModel.kt`에 대응. 화면에 돌아올 때마다 [loadMyPage]로
/// 다시 불러온다(Android `ON_START`). 이미 받은 값이 있으면 스켈레톤 없이 갱신.
class MyPageNotifier extends AutoDisposeNotifier<MyPageState> {
  var _summaryRequest = 0;
  var _previewRequest = 0;

  var _disposed = false;

  @override
  MyPageState build() {
    ref.onDispose(() => _disposed = true);
    Future.microtask(loadMyPage);
    return const MyPageState();
  }

  Future<void> loadMyPage() async {
    await Future.wait([_getMyPageSummary(), _getMyRegistrationsPreview()]);
  }

  Future<void> _getMyPageSummary() async {
    final request = ++_summaryRequest;
    if (state.summary == null) {
      state = state.copyWith(summaryLoadState: MyPageLoadState.loading);
    }

    final result = await ref.read(myPageRepositoryProvider).getMyPageSummary();
    if (_disposed || request != _summaryRequest) return;

    switch (result) {
      case Ok(:final value):
        state = state.copyWith(
          summary: value,
          summaryLoadState: MyPageLoadState.success,
        );
      case Err():
        state = state.copyWith(
          summaryLoadState: state.summary == null
              ? MyPageLoadState.failure
              : MyPageLoadState.success,
        );
    }
  }

  Future<void> _getMyRegistrationsPreview() async {
    final request = ++_previewRequest;
    if (state.applicationLoadState != MyPageLoadState.success) {
      state = state.copyWith(applicationLoadState: MyPageLoadState.loading);
    }

    final result = await ref
        .read(myPageRepositoryProvider)
        .getMyRegistrationsPreview();
    if (_disposed || request != _previewRequest) return;

    switch (result) {
      case Ok(:final value):
        state = state.copyWith(
          applicationList: value,
          applicationLoadState: MyPageLoadState.success,
        );
      case Err():
        // 미리보기만 실패하면 영역을 숨긴다(받은 값이 있으면 유지).
        state = state.copyWith(
          applicationLoadState:
              state.applicationLoadState == MyPageLoadState.success
              ? MyPageLoadState.success
              : MyPageLoadState.failure,
        );
    }
  }
}
