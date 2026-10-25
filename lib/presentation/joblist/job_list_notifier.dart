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
  @override
  JobListState build() {
    Future.microtask(getJobList);
    return const JobListState();
  }

  void updateSelectedChips(String label) {
    state = state.copyWith(
      selectedCategories: toggleJobCategorySelection(
        state.selectedCategories,
        label,
      ),
    );
    getJobList();
  }

  Future<void> getJobList() async {
    state = state.copyWith(jobListUiState: const UiStateLoading());

    final category = state.selectedCategories.isEmpty
        ? null
        : state.selectedCategories.map((c) => c.label).toList();
    final result = await ref
        .read(jobListRepositoryProvider)
        .getJobList(category);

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
