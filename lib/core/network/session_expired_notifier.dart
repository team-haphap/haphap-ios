import 'dart:async';

/// Android `SessionExpiredNotifier.kt`에 대응 — 토큰 재발급까지 실패해서
/// 세션이 만료됐음을 앱 최상단(`main.dart`)에 알린다.
///
/// 로그아웃 시 ProviderScope를 통째로 새로 만들기 때문에(`app_restart.dart`)
/// Provider가 아닌 전역 싱글턴으로 둔다 — 그래야 구독이 끊기지 않는다.
class SessionExpiredNotifier {
  final _controller = StreamController<void>.broadcast();

  Stream<void> get event => _controller.stream;

  void notifySessionExpired() => _controller.add(null);
}

final sessionExpiredNotifier = SessionExpiredNotifier();
