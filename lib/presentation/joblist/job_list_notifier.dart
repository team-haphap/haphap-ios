import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/ui_state.dart';
import '../../core/util/result.dart';
import '../../data/model/joblist/job_list_item_model.dart';
import '../../domain/entity/home/job_category.dart';
import 'job_list_riverpod.dart';

/// Android `JobListContract.State`에 대응.
class JobListState {
  const JobListState({
    this.selectedCategories = const {},
    this.jobList = const [],
    this.jobListUiState = const UiStateIdle(),
  });

  /// 비어있으면 "전체" 선택을 의미한다.
  final Set<JobCategory> selectedCategories;
  final List<JobListItemModel> jobList;
  final UiState<List<JobListItemModel>> jobListUiState;

  JobListState copyWith({
    Set<JobCategory>? selectedCategories,
    List<JobListItemModel>? jobList,
    UiState<List<JobListItemModel>>? jobListUiState,
  }) {
    return JobListState(
      selectedCategories: selectedCategories ?? this.selectedCategories,
      jobList: jobList ?? this.jobList,
      jobListUiState: jobListUiState ?? this.jobListUiState,
    );
  }
}

/// Android `JobListViewModel.kt`에 대응.
class JobListNotifier extends AutoDisposeNotifier<JobListState> {
  bool _disposed = false;

  /// 가장 최근 요청 번호 — 칩을 빠르게 바꿀 때 늦게 도착한 이전 응답이
  /// 최신 결과를 덮지 않게 한다.
  int _request = 0;

  @override
  JobListState build() {
    ref.onDispose(() => _disposed = true);
    Future.microtask(getJobList);
    return const JobListState();
  }

  void updateSelectedChips(String label) {
    final next = toggleJobCategorySelection(state.selectedCategories, label);
    // 이미 선택된 상태를 다시 누르면(전체 재탭, 하나 남은 칩) 그대로 둔다.
    // 단, 불러오기에 실패한 상태라면 다시 시도한다.
    if (setEquals(next, state.selectedCategories) &&
        state.jobListUiState is! UiStateFailure) {
      return;
    }
    state = state.copyWith(selectedCategories: next);
    getJobList();
  }

  Future<void> getJobList() async {
    if (_disposed) return;
    final request = ++_request;
    state = state.copyWith(jobListUiState: const UiStateLoading());

    final category = state.selectedCategories.isEmpty
        ? null
        : state.selectedCategories.map((c) => c.label).toList();
    final result = await ref
        .read(jobListRepositoryProvider)
        .getJobList(category);
    if (_disposed || request != _request) return;

    switch (result) {
      case Ok(:final value):
        state = state.copyWith(
          jobList: value,
          jobListUiState: UiStateSuccess(value),
        );
      case Err(:final error):
        state = state.copyWith(
          jobListUiState: UiStateFailure(error.toString()),
        );
    }
  }
}
