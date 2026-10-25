import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/util/result.dart';
import '../../core/widgets/toast/haphap_toast_trigger.dart';
import '../../core/widgets/toast/haphap_toast_visuals.dart';
import '../../data/model/detail/job_participant_model.dart';
import '../../data/model/detail/job_result_model.dart';
import '../../data/model/detail/job_result_tab_model.dart';
import '../../data/model/detail/job_step_model.dart';
import '../../data/model/detail/job_step_report_model.dart';
import '../../data/model/detail/job_title_model.dart';
import 'job_detail_riverpod.dart';
import 'job_detail_side_effect.dart';
import 'job_detail_ui_state.dart';

/// Android `JobDetailContract.State`에 대응.
class JobDetailState {
  const JobDetailState({
    this.titleInfo = const JobTitleModel(),
    this.bannerImageUrl = '',
    this.isAlarmActive = false,
    this.stages = const [],
    this.resultTabs = const [],
    this.selectedTab = 0,
    this.result = const JobResultModel(),
    this.participant = const JobParticipantModel(),
    this.reports = const [],
    this.uiState = const JobDetailUiStateIdle(),
    this.sideEffect,
  });

  final JobTitleModel titleInfo;
  final String bannerImageUrl;
  final bool isAlarmActive;
  final List<JobStepModel> stages;
  final List<JobResultTabModel> resultTabs;
  final int selectedTab;
  final JobResultModel result;
  final JobParticipantModel participant;
  final List<JobStepReportModel> reports;
  final JobDetailUiState uiState;
  final JobDetailSideEffect? sideEffect;

  JobDetailState copyWith({
    JobTitleModel? titleInfo,
    String? bannerImageUrl,
    bool? isAlarmActive,
    List<JobStepModel>? stages,
    List<JobResultTabModel>? resultTabs,
    int? selectedTab,
    JobResultModel? result,
    JobParticipantModel? participant,
    List<JobStepReportModel>? reports,
    JobDetailUiState? uiState,
    JobDetailSideEffect? sideEffect,
    bool clearSideEffect = false,
  }) {
    return JobDetailState(
      titleInfo: titleInfo ?? this.titleInfo,
      bannerImageUrl: bannerImageUrl ?? this.bannerImageUrl,
      isAlarmActive: isAlarmActive ?? this.isAlarmActive,
      stages: stages ?? this.stages,
      resultTabs: resultTabs ?? this.resultTabs,
      selectedTab: selectedTab ?? this.selectedTab,
      result: result ?? this.result,
      participant: participant ?? this.participant,
      reports: reports ?? this.reports,
      uiState: uiState ?? this.uiState,
      sideEffect: clearSideEffect ? null : (sideEffect ?? this.sideEffect),
    );
  }
}

/// Android `JobDetailViewModel.kt`에 대응.
class JobDetailNotifier extends AutoDisposeFamilyNotifier<JobDetailState, int> {
  int get _postingId => arg;

  @override
  JobDetailState build(int arg) {
    Future.microtask(() {
      _fetchJobPostingDetail();
      _fetchJobPostingStages();
      _fetchJobPostingStageStatuses();
      _recordView();
      _viewCount();
    });
    return const JobDetailState();
  }

  Future<void> _fetchJobPostingDetail() async {
    state = state.copyWith(uiState: const JobDetailUiStateLoading());

    final result = await ref
        .read(jobDetailRepositoryProvider)
        .getJobPostingDetail(_postingId);

    switch (result) {
      case Ok(:final value):
        state = state.copyWith(
          titleInfo: value.titleInfo,
          bannerImageUrl: value.bannerImageUrl,
          participant: value.participant,
          reports: value.reports,
          isAlarmActive: value.alarmEnabled,
          uiState: const JobDetailUiStateSuccess(),
        );
      case Err(:final error):
        state = state.copyWith(
          uiState: JobDetailUiStateFailure(error.toString()),
        );
    }
  }

  Future<void> _fetchJobPostingStages() async {
    final result = await ref
        .read(jobDetailRepositoryProvider)
        .getJobPostingStages(_postingId);

    switch (result) {
      case Ok(:final value):
        state = state.copyWith(resultTabs: value);
        if (state.selectedTab < value.length) {
          _fetchJobPostingStageStatistic(value[state.selectedTab].stageId);
        }
      case Err(:final error):
        state = state.copyWith(
          uiState: JobDetailUiStateFailure(error.toString()),
        );
    }
  }

  Future<void> _fetchJobPostingStageStatuses() async {
    final result = await ref
        .read(jobDetailRepositoryProvider)
        .getJobPostingStageStatuses(_postingId);

    switch (result) {
      case Ok(:final value):
        state = state.copyWith(stages: value);
      case Err(:final error):
        state = state.copyWith(
          uiState: JobDetailUiStateFailure(error.toString()),
        );
    }
  }

  Future<void> _fetchJobPostingStageStatistic(int stageId) async {
    final result = await ref
        .read(jobDetailRepositoryProvider)
        .getJobPostingStageStatistic(_postingId, stageId);

    switch (result) {
      case Ok(:final value):
        state = state.copyWith(result: value);
      case Err(:final error):
        state = state.copyWith(
          uiState: JobDetailUiStateFailure(error.toString()),
        );
    }
  }

  Future<void> _recordView() async {
    final result = await ref
        .read(viewCountRepositoryProvider)
        .patchRecordView(_postingId);
    if (result case Err(:final error)) {
      debugPrint('recordView 실패: $error');
    }
  }

  Future<void> _viewCount() async {
    final result = await ref
        .read(viewCountRepositoryProvider)
        .patchViewCount(_postingId);
    if (result case Err(:final error)) {
      debugPrint('viewCount 실패: $error');
    }
  }

  void onRegisterClick() {
    state = state.copyWith(sideEffect: NavigateToRegister(_postingId));
  }

  void consumeSideEffect() {
    state = state.copyWith(clearSideEffect: true);
  }

  Future<void> onRefreshClick() async {
    final result = await ref
        .read(jobDetailRepositoryProvider)
        .getJobPostingDetail(_postingId);

    switch (result) {
      case Ok(:final value):
        state = state.copyWith(reports: value.reports);
      case Err(:final error):
        debugPrint('onRefreshClick 실패: $error');
    }
  }

  void updateSelectedTab(int index) {
    state = state.copyWith(selectedTab: index);
    if (index >= 0 && index < state.resultTabs.length) {
      _fetchJobPostingStageStatistic(state.resultTabs[index].stageId);
    }
  }

  Future<void> onAlarmClick() async {
    final isAlarmActive = state.isAlarmActive;
    final repository = ref.read(jobDetailRepositoryProvider);

    if (isAlarmActive) {
      final result = await repository.deleteJobPostingAlarm(_postingId);
      switch (result) {
        case Ok():
          state = state.copyWith(isAlarmActive: false);
          showHapHapToast(const HapHapToastVisuals(message: '알림 설정이 해제되었어요!'));
        case Err(:final error):
          debugPrint('deleteJobPostingAlarm 실패: $error');
      }
    } else {
      final result = await repository.setJobPostingAlarm(_postingId);
      switch (result) {
        case Ok():
          state = state.copyWith(isAlarmActive: true);
          showHapHapToast(const HapHapToastVisuals(message: '알림 설정이 완료되었어요!'));
        case Err(:final error):
          debugPrint('setJobPostingAlarm 실패: $error');
      }
    }
  }
}
