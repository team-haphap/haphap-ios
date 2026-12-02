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
import '../scrap/scrap_sync.dart';
import '../scrap/scrap_list_notifier.dart';
import 'job_detail_riverpod.dart';
import 'job_detail_side_effect.dart';
import 'job_detail_ui_state.dart';

/// Android `JobDetailContract.State`에 대응.
class JobDetailState {
  const JobDetailState({
    this.titleInfo = const JobTitleModel(),
    this.bannerImageUrl = '',
    this.isAlarmActive = false,
    this.isScrapActive = false,
    this.stages = const [],
    this.resultTabs = const [],
    this.selectedTab = 0,
    this.result = const JobResultModel(),
    this.participant = const JobParticipantModel(),
    this.reports = const [],
    this.uiState = const JobDetailUiStateIdle(),
    this.sideEffect,
    this.hasLoadedDetail = false,
    this.resultStageId,
  });

  /// 공고 정보를 한 번이라도 받았는지 — 받기 전에는 알림·등록 버튼을 막는다
  /// (빈 화면에서 잘못된 알림 상태로 요청하지 않게).
  final bool hasLoadedDetail;

  /// [result]가 어느 전형의 집계인지. 선택한 칩과 다르면(불러오는 중·실패)
  /// 숫자 대신 '-'를 보여준다.
  final int? resultStageId;

  final JobTitleModel titleInfo;
  final String bannerImageUrl;
  final bool isAlarmActive;
  final bool isScrapActive;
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
    bool? isScrapActive,
    List<JobStepModel>? stages,
    List<JobResultTabModel>? resultTabs,
    int? selectedTab,
    JobResultModel? result,
    JobParticipantModel? participant,
    List<JobStepReportModel>? reports,
    JobDetailUiState? uiState,
    JobDetailSideEffect? sideEffect,
    bool clearSideEffect = false,
    bool? hasLoadedDetail,
    int? resultStageId,
    bool clearResultStageId = false,
  }) {
    return JobDetailState(
      titleInfo: titleInfo ?? this.titleInfo,
      bannerImageUrl: bannerImageUrl ?? this.bannerImageUrl,
      isAlarmActive: isAlarmActive ?? this.isAlarmActive,
      isScrapActive: isScrapActive ?? this.isScrapActive,
      stages: stages ?? this.stages,
      resultTabs: resultTabs ?? this.resultTabs,
      selectedTab: selectedTab ?? this.selectedTab,
      result: result ?? this.result,
      participant: participant ?? this.participant,
      reports: reports ?? this.reports,
      uiState: uiState ?? this.uiState,
      sideEffect: clearSideEffect ? null : (sideEffect ?? this.sideEffect),
      hasLoadedDetail: hasLoadedDetail ?? this.hasLoadedDetail,
      resultStageId: clearResultStageId
          ? null
          : (resultStageId ?? this.resultStageId),
    );
  }
}

/// Android `JobDetailViewModel.kt`에 대응.
class JobDetailNotifier extends AutoDisposeFamilyNotifier<JobDetailState, int> {
  int get _postingId => arg;
  bool _disposed = false;

  @override
  JobDetailState build(int arg) {
    ref.onDispose(() => _disposed = true);
    Future.microtask(() {
      state = state.copyWith(uiState: const JobDetailUiStateLoading());
      _load();
      _recordView();
      _viewCount();
    });
    return const JobDetailState();
  }

  /// 사용자가 전형 칩을 직접 골랐는지 — 새로고침해도 고른 전형을 유지한다.
  int? _userSelectedStageId;

  void setNotificationStage(int stageId) {
    _userSelectedStageId = stageId;
    final index = state.resultTabs.indexWhere((tab) => tab.stageId == stageId);
    if (index >= 0) {
      Future.microtask(() {
        if (!_disposed) updateSelectedTab(index);
      });
    }
  }

  /// 새로고침 진행 중 — 연타해도 한 번만 부른다.
  Future<void>? _loading;

  /// 공고 정보·전형 단계·등록 결과·참여자·실시간 제보를 모두 불러온다
  /// (화면설계서: 페이지 진입·새로고침 버튼 탭 시 그 시점 정보로 갱신).
  Future<void> _load() {
    return _loading ??= Future.wait([
      _fetchJobPostingDetail(),
      _fetchStagesAndStatistic(),
    ]).whenComplete(() => _loading = null);
  }

  Future<void> _fetchJobPostingDetail() async {
    // 이 요청이 나간 뒤 알림을 바꿨다면, 응답의 (이전) 알림 상태는 쓰지 않는다.
    final alarmRevision = _alarmRevision;
    final scrapRevision = _scrapRevision;
    final scrapSync = ref.read(scrapSyncProvider);
    final scrapPendingAtStart = scrapSync.isPending(_postingId);
    final result = await ref
        .read(jobDetailRepositoryProvider)
        .getJobPostingDetail(_postingId);
    if (_disposed) return;

    switch (result) {
      case Ok(:final value):
        state = state.copyWith(
          titleInfo: value.titleInfo,
          bannerImageUrl: value.bannerImageUrl,
          participant: value.participant,
          reports: value.reports,
          // 알림 요청이 오가는 중이거나 그 사이 바꿨다면 덮어쓰지 않는다.
          isAlarmActive: _alarmBusy || alarmRevision != _alarmRevision
              ? null
              : value.alarmEnabled,
          // 찜도 같은 기준: 요청 중이거나 그 사이 바꿨다면 응답 값을 쓰지 않는다.
          isScrapActive: _canApplyScrap(scrapRevision, scrapPendingAtStart)
              ? value.isScrapped
              : null,
          uiState: const JobDetailUiStateSuccess(),
          hasLoadedDetail: true,
        );
        _afterDetailScrap(value.isScrapped, scrapRevision, scrapPendingAtStart);
      case Err(:final error):
        // 이미 보이던 정보는 그대로 둔다(새로고침 실패).
        state = state.copyWith(
          uiState: JobDetailUiStateFailure(error.toString()),
        );
    }
  }

  /// 전형 칩 목록과 진행 상태를 함께 받은 뒤, 처음에는 서버가 정한
  /// 현재 전형(없으면 첫 번째 전형)을 골라 그 집계를 불러온다.
  Future<void> _fetchStagesAndStatistic() async {
    final repo = ref.read(jobDetailRepositoryProvider);
    final (tabsResult, stepsResult) = await (
      repo.getJobPostingStages(_postingId),
      repo.getJobPostingStageStatuses(_postingId),
    ).wait;
    if (_disposed) return;

    int? defaultStageId;
    if (stepsResult case Ok(:final value)) {
      state = state.copyWith(stages: value.steps);
      defaultStageId = value.defaultSelectedStageId;
    } else if (stepsResult case Err(:final error)) {
      debugPrint('전형 단계 진행 상태 조회 실패: $error');
    }

    switch (tabsResult) {
      case Ok(:final value):
        var index = value.indexWhere((t) => t.stageId == _userSelectedStageId);
        if (index < 0) {
          index = value.indexWhere((t) => t.stageId == defaultStageId);
        }
        if (index < 0) index = 0;
        state = state.copyWith(resultTabs: value, selectedTab: index);
        if (value.isEmpty) {
          _statisticRequest++; // 오는 중인 이전 집계는 버린다.
          state = state.copyWith(clearResultStageId: true);
        }
        // 집계는 따로 기다리지 않는다(느려도 다음 새로고침을 막지 않게).
        if (index < value.length) {
          _fetchJobPostingStageStatistic(value[index].stageId);
        }
      case Err(:final error):
        debugPrint('전형 목록 조회 실패: $error');
    }
  }

  /// 집계 요청 번호 — 칩을 빠르게 바꿨을 때 늦게 온 이전 칩의 숫자가
  /// 지금 칩 아래에 보이지 않게 한다.
  int _statisticRequest = 0;

  Future<void> _fetchJobPostingStageStatistic(int stageId) async {
    final request = ++_statisticRequest;
    final result = await ref
        .read(jobDetailRepositoryProvider)
        .getJobPostingStageStatistic(_postingId, stageId);
    if (_disposed || request != _statisticRequest) return;

    switch (result) {
      case Ok(:final value):
        state = state.copyWith(result: value, resultStageId: stageId);
      case Err(:final error):
        debugPrint('전형별 집계 조회 실패: $error');
        // 이전 전형의 숫자가 지금 칩 아래 남지 않게.
        if (state.resultStageId != stageId) {
          state = state.copyWith(clearResultStageId: true);
        }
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
    if (!state.hasLoadedDetail) return;
    state = state.copyWith(sideEffect: NavigateToRegister(_postingId));
  }

  void consumeSideEffect() {
    state = state.copyWith(clearSideEffect: true);
  }

  /// 새로고침 버튼 — 탭한 시점 기준으로 모든 정보를 다시 불러온다.
  Future<void> onRefreshClick() => _load();

  void updateSelectedTab(int index) {
    if (index < 0 || index >= state.resultTabs.length) return;
    final stageId = state.resultTabs[index].stageId;
    _userSelectedStageId = stageId;
    state = state.copyWith(selectedTab: index);
    _fetchJobPostingStageStatistic(stageId);
  }

  /// 알림 설정·해제 요청 중 — 연타해도 한 번만 보낸다.
  bool _alarmBusy = false;

  /// 알림을 바꾼 횟수 — 바꾸기 전에 출발한 상세 응답이 되돌리지 않게.
  int _alarmRevision = 0;

  Future<void> onAlarmClick() async {
    if (_alarmBusy || !state.hasLoadedDetail) return;
    _alarmBusy = true;
    try {
      final isAlarmActive = state.isAlarmActive;
      final repository = ref.read(jobDetailRepositoryProvider);
      final result = isAlarmActive
          ? await repository.deleteJobPostingAlarm(_postingId)
          : await repository.setJobPostingAlarm(_postingId);
      if (_disposed) return;
      switch (result) {
        case Ok():
          _alarmRevision++;
          state = state.copyWith(isAlarmActive: !isAlarmActive);
          // 화면설계서: 설정·해제할 때마다 토스트(3초).
          showHapHapToast(
            HapHapToastVisuals(
              message: isAlarmActive ? '알림 설정이 해제되었어요!' : '알림 설정이 완료되었어요!',
            ),
          );
        case Err(:final error):
          debugPrint('알림 ${isAlarmActive ? '해제' : '설정'} 실패: $error');
      }
    } finally {
      _alarmBusy = false;
    }
  }

  /// 찜 요청 중 — 연타해도 한 번만 보낸다(Android `scrapJob`과 같음).
  bool _scrapBusy = false;

  /// 찜을 바꾼 횟수 — 바꾸기 전에 출발한 상세 응답이 되돌리지 않게.
  int _scrapRevision = 0;

  /// 내 찜 요청 중에 도착한 상세 응답의 찜 값 — 요청이 실패하면 이 값을 쓴다.
  bool? _heldScrap;

  bool _canApplyScrap(int revision, bool pendingAtStart) =>
      !_scrapBusy &&
      revision == _scrapRevision &&
      !pendingAtStart &&
      !ref.read(scrapSyncProvider).isPending(_postingId);

  /// 상세 응답의 찜 값을 바로 못 쓴 경우의 처리.
  void _afterDetailScrap(bool isScrapped, int revision, bool pendingAtStart) {
    if (_canApplyScrap(revision, pendingAtStart)) return;
    if (_scrapBusy && revision == _scrapRevision) {
      _heldScrap = isScrapped;
      return;
    }
    // 다른 화면(찜 목록)에서 보낸 요청이 진행 중이었다면, 끝난 뒤 그 결과로 맞춘다.
    final sync = ref.read(scrapSyncProvider);
    sync.settled(_postingId).then((_) {
      if (_disposed || _scrapBusy || revision != _scrapRevision) return;
      state = state.copyWith(
        isScrapActive: sync.confirmedState(_postingId) ?? isScrapped,
      );
    });
  }

  /// 화면설계서: 찜 추가·취소할 때마다 토스트. 실패하면 상태 그대로, 토스트 없음.
  Future<void> onScrapClick() async {
    if (_scrapBusy || !state.hasLoadedDetail) return;
    _scrapBusy = true;
    _heldScrap = null;
    try {
      final isScrapActive = state.isScrapActive;
      final result = await ref
          .read(scrapSyncProvider)
          .setScrapped(_postingId, !isScrapActive);
      if (_disposed) return;
      switch (result) {
        case Ok(:final value):
          _scrapRevision++;
          state = state.copyWith(isScrapActive: value);
          showHapHapToast(
            HapHapToastVisuals(
              message: value ? scrapAddedMessage : scrapRemovedMessage,
              isAlarm: false,
            ),
          );
        case Err(:final error):
          debugPrint('찜 ${isScrapActive ? '취소' : '추가'} 실패: $error');
          // 요청 중에 받은 최신 상세 값이 있으면 그걸로 맞춘다.
          if (_heldScrap case final held?) {
            state = state.copyWith(isScrapActive: held);
          }
      }
    } finally {
      _heldScrap = null;
      _scrapBusy = false;
    }
  }
}
