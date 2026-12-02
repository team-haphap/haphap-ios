import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/util/result.dart';
import '../../core/widgets/toast/haphap_toast_trigger.dart';
import '../../core/widgets/toast/haphap_toast_visuals.dart';
import '../../data/model/scrap/scrap_model.dart';
import '../mypage/mypage_riverpod.dart';

const scrapRemovedMessage = '찜한 공고에서 취소했어요';
const scrapAddedMessage = '찜한 공고에 추가했어요';

/// Android `ScrapListContract.State`에 대응.
class ScrapListState {
  const ScrapListState({
    this.scrapList = const [],
    this.isLoaded = false,
    this.isError = false,
  });

  final List<ScrapModel> scrapList;
  final bool isLoaded;
  final bool isError;

  bool get isEmpty => isLoaded && !isError && scrapList.isEmpty;

  ScrapListState copyWith({
    List<ScrapModel>? scrapList,
    bool? isLoaded,
    bool? isError,
  }) {
    return ScrapListState(
      scrapList: scrapList ?? this.scrapList,
      isLoaded: isLoaded ?? this.isLoaded,
      isError: isError ?? this.isError,
    );
  }
}

/// Android `ScrapListViewModel.kt`에 대응. 화면설계서 정책:
/// - 찜 해제해도 지금 목록에는 남겨 두고, 화면에 다시 들어올 때 갱신
/// - 찜 버튼 상태는 누르자마자 바뀌고, 여러 번 누르면 마지막 요청 기준
/// - 실패하면 요청 전 상태로 되돌리고 토스트는 없음
class ScrapListNotifier extends AutoDisposeNotifier<ScrapListState> {
  var _loadRequest = 0;

  /// 공고별 마지막 요청 번호 — 늦게 온 옛 응답은 버린다.
  final _latestToggle = <int, int>{};
  var _toggleSeq = 0;

  /// 서버가 마지막으로 확인해 준 찜 상태(실패 시 되돌릴 값).
  final _confirmed = <int, bool>{};
  var _disposed = false;

  @override
  ScrapListState build() {
    ref.onDispose(() => _disposed = true);
    Future.microtask(getScraps);
    return const ScrapListState();
  }

  Future<void> getScraps() async {
    final request = ++_loadRequest;
    final result = await ref.read(scrapRepositoryProvider).getScraps();
    if (_disposed || request != _loadRequest) return;

    switch (result) {
      case Ok(:final value):
        _latestToggle.clear();
        _confirmed
          ..clear()
          ..addEntries(value.map((e) => MapEntry(e.postingId, true)));
        state = state.copyWith(
          scrapList: value,
          isLoaded: true,
          isError: false,
        );
      case Err():
        // 이미 목록이 있으면 그대로 두고, 처음이면 에러 화면.
        state = state.copyWith(
          isLoaded: true,
          isError: !state.isLoaded || state.isError,
        );
    }
  }

  Future<void> onScrapClick(int postingId) async {
    final index = state.scrapList.indexWhere((e) => e.postingId == postingId);
    if (index < 0) return;
    final want = !state.scrapList[index].isScrapped;
    final seq = ++_toggleSeq;
    _latestToggle[postingId] = seq;
    _setScrapped(postingId, want);

    final repository = ref.read(scrapRepositoryProvider);
    final result = want
        ? await repository.postScrap(postingId)
        : await repository.deleteScrap(postingId);
    if (_disposed || _latestToggle[postingId] != seq) return;

    switch (result) {
      case Ok(:final value):
        _confirmed[postingId] = value;
        _setScrapped(postingId, value);
        showHapHapToast(
          HapHapToastVisuals(
            message: value ? scrapAddedMessage : scrapRemovedMessage,
            isAlarm: false,
          ),
        );
      case Err():
        _setScrapped(postingId, _confirmed[postingId] ?? !want);
    }
  }

  void _setScrapped(int postingId, bool isScrapped) {
    state = state.copyWith(
      scrapList: [
        for (final scrap in state.scrapList)
          scrap.postingId == postingId
              ? scrap.copyWith(isScrapped: isScrapped)
              : scrap,
      ],
    );
  }
}

final scrapListProvider =
    NotifierProvider.autoDispose<ScrapListNotifier, ScrapListState>(
      ScrapListNotifier.new,
    );
