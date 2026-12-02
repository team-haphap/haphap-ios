import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/ui_state.dart';
import '../../core/util/result.dart';
import '../../core/widgets/toast/haphap_toast_trigger.dart';
import '../../core/widgets/toast/haphap_toast_visuals.dart';
import '../../data/model/joblist/job_list_item_model.dart';
import '../../domain/entity/home/job_category.dart';
import 'job_list_riverpod.dart';

/// Android `JobListContract.State`에 대응.
class JobListState {
  const JobListState({
    this.selectedCategories = const {},
    this.jobList = const [],
    this.isInitialLoading = true,
    this.jobListUiState = const UiStateIdle(),
  });

  /// 비어있으면 "전체" 선택을 의미한다.
  final Set<JobCategory> selectedCategories;
  final List<JobListItemModel> jobList;
  final bool isInitialLoading;
  final UiState<List<JobListItemModel>> jobListUiState;

  JobListState copyWith({
    Set<JobCategory>? selectedCategories,
    List<JobListItemModel>? jobList,
    bool? isInitialLoading,
    UiState<List<JobListItemModel>>? jobListUiState,
  }) {
    return JobListState(
      selectedCategories: selectedCategories ?? this.selectedCategories,
      jobList: jobList ?? this.jobList,
      isInitialLoading: isInitialLoading ?? this.isInitialLoading,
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
    _selectCategories(
      toggleJobCategorySelection(state.selectedCategories, label),
    );
  }

  void applySelectedCategories(Set<JobCategory> categories) {
    final ordered = JobCategory.values.where(categories.contains).toSet();
    _selectCategories(ordered);
    if (ordered.isNotEmpty) {
      final labels = ordered.map((category) => category.label).join(', ');
      showHapHapToast(
        HapHapToastVisuals(message: '$labels 직군의 공고를 볼 수 있어요', isAlarm: false),
      );
    }
  }

  void _selectCategories(Set<JobCategory> next) {
    if (setEquals(next, state.selectedCategories) &&
        state.jobListUiState is! UiStateFailure) {
      return;
    }
    state = state.copyWith(selectedCategories: next);
    getJobList();
  }

  Future<void> refresh() => _loadJobList(keepCurrent: true);

  Future<void> getJobList() => _loadJobList();

  Future<void> _loadJobList({bool keepCurrent = false}) async {
    if (_disposed) return;
    final request = ++_request;
    final keepVisible = keepCurrent && state.jobListUiState is UiStateSuccess;
    if (!keepVisible) {
      state = state.copyWith(jobListUiState: const UiStateLoading());
    }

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
          isInitialLoading: false,
          jobListUiState: UiStateSuccess(value),
        );
      case Err(:final error):
        if (keepVisible) return;
        state = state.copyWith(
          isInitialLoading: false,
          jobListUiState: UiStateFailure(error.toString()),
        );
    }
  }
}
