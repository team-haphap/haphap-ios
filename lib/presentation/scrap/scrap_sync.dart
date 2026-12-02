import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/util/result.dart';
import '../mypage/mypage_riverpod.dart';

/// 찜 추가·취소 요청을 앱 전체에서 한 곳으로 보낸다.
///
/// 찜 목록과 공고 상세가 같은 공고를 각자 바꾸면, 화면을 오가는 사이 요청과
/// 조회 순서가 뒤바뀌어 두 화면의 하트가 달라질 수 있다. 그래서
/// - 같은 공고의 요청은 보낸 순서대로 하나씩 처리하고
/// - 서버가 마지막으로 확정해 준 찜 상태를 기억해 두며
/// - 조회 화면은 [settled]로 진행 중인 요청이 끝난 뒤 값을 읽는다.
class ScrapSync {
  ScrapSync(this._ref);

  final Ref _ref;
  final _pending = <int, Future<Result<bool>>>{};
  final _confirmed = <int, bool>{};

  bool isPending(int postingId) => _pending.containsKey(postingId);

  /// 서버가 마지막으로 확정해 준 찜 상태(이 앱 실행 중에 바꾼 적이 없으면 null).
  bool? confirmedState(int postingId) => _confirmed[postingId];

  Future<Result<bool>> setScrapped(int postingId, bool scrapped) {
    final previous = _pending[postingId];
    final request = () async {
      if (previous != null) await previous;
      final repository = _ref.read(scrapRepositoryProvider);
      final result = scrapped
          ? await repository.postScrap(postingId)
          : await repository.deleteScrap(postingId);
      if (result case Ok(:final value)) _confirmed[postingId] = value;
      return result;
    }();
    _pending[postingId] = request;
    request.whenComplete(() {
      if (identical(_pending[postingId], request)) _pending.remove(postingId);
    });
    return request;
  }

  /// 진행 중인 찜 요청이 모두(또는 [postingId] 것만) 끝날 때까지 기다린다.
  Future<void> settled([int? postingId]) async {
    while (true) {
      final waiting = postingId == null
          ? _pending.values.toList()
          : [?_pending[postingId]];
      if (waiting.isEmpty) return;
      await Future.wait(waiting);
    }
  }
}

/// 화면이 닫혀도 요청 순서와 확정 상태를 이어가도록 유지한다.
final scrapSyncProvider = Provider<ScrapSync>(ScrapSync.new);
