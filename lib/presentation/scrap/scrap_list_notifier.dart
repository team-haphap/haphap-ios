import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/util/result.dart';
import '../../core/widgets/toast/haphap_toast_trigger.dart';
import '../../core/widgets/toast/haphap_toast_visuals.dart';
import '../../data/model/scrap/scrap_model.dart';
import '../mypage/mypage_riverpod.dart';
import 'scrap_sync.dart';

const scrapRemovedMessage = '찜한 공고에서 취소했어요.';
const scrapAddedMessage = '찜한 공고에 추가했어요.';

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
/// - 찜 버튼 상태는 누르자마자 바뀌고, 여러 번 누르면 마지막 선택 기준
/// - 실패하면 요청 전 상태로 되돌리고 토스트는 없음
///
/// 서버 순서가 뒤바뀌지 않도록 공고별 요청은 하나씩 보내고, 진행 중에 더
/// 누르면 마지막 선택만 이어서 반영한다.
class ScrapListNotifier extends AutoDisposeNotifier<ScrapListState> {
  var _loadRequest = 0;

  /// 사용자가 마지막으로 고른 찜 상태.
  final _desired = <int, bool>{};

  /// 서버가 마지막으로 확인해 준 찜 상태(실패 시 되돌릴 값).
  final _confirmed = <int, bool>{};

  /// 요청을 보내는 중인 공고.
  final _syncing = <int>{};
  var _disposed = false;

  @override
  ScrapListState build() {
    ref.onDispose(() => _disposed = true);
    Future.microtask(getScraps);
    return const ScrapListState();
  }

  Future<void> getScraps() async {
    final request = ++_loadRequest;
    final repository = ref.read(scrapRepositoryProvider);
    // 공고 상세 등에서 보낸 찜 요청이 끝난 뒤에 불러와야 목록이 서버와 맞는다.
    await ref.read(scrapSyncProvider).settled();
    if (_disposed || request != _loadRequest) return;
    final result = await repository.getScraps();
    if (_disposed || request != _loadRequest) return;

    switch (result) {
      case Ok(:final value):
        for (final scrap in value) {
          if (!_syncing.contains(scrap.postingId)) {
            _confirmed[scrap.postingId] = true;
            _desired.remove(scrap.postingId);
          }
        }
        state = state.copyWith(
          // 반영 중인 공고는 사용자가 고른 상태를 그대로 보여준다.
          scrapList: [
            for (final scrap in value)
              _syncing.contains(scrap.postingId)
                  ? scrap.copyWith(isScrapped: _desired[scrap.postingId])
                  : scrap,
          ],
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
    final current = state.scrapList[index].isScrapped;
    _confirmed.putIfAbsent(postingId, () => current);
    _desired[postingId] = !current;
    _setScrapped(postingId, !current);
    if (_syncing.contains(postingId)) return;

    _syncing.add(postingId);
    try {
      await _sync(postingId);
    } finally {
      _syncing.remove(postingId);
    }
  }

  Future<void> _sync(int postingId) async {
    final sync = ref.read(scrapSyncProvider);
    while (!_disposed && _desired[postingId] != _confirmed[postingId]) {
      final want = _desired[postingId]!;
      final result = await sync.setScrapped(postingId, want);
      if (_disposed) return;

      switch (result) {
        case Ok(:final value):
          _confirmed[postingId] = value;
          // 그 사이 다시 눌렀으면 이어서 반영하고, 토스트는 마지막에만.
          if (_desired[postingId] == value) {
            _setScrapped(postingId, value);
            showHapHapToast(
              HapHapToastVisuals(
                message: value ? scrapAddedMessage : scrapRemovedMessage,
                isAlarm: false,
              ),
            );
          } else if (_desired[postingId] != want) {
            continue;
          } else {
            // 서버가 다른 상태를 돌려주면 서버 기준으로 맞춘다.
            _desired[postingId] = value;
            _setScrapped(postingId, value);
          }
        case Err():
          final confirmed = _confirmed[postingId] ?? !want;
          _desired[postingId] = confirmed;
          _setScrapped(postingId, confirmed);
          return;
      }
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
