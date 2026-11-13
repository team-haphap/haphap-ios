import 'package:flutter_test/flutter_test.dart';
import 'package:haphap_ios/presentation/login/kakao_talk_return_watcher.dart';

const _grace = Duration(milliseconds: 20);
Future<void> _waitPastGrace() =>
    Future<void>.delayed(_grace + const Duration(milliseconds: 30));

void main() {
  late KakaoTalkReturnWatcher watcher;
  late List<int> released;

  void resume() => watcher.onAppResumed(released.add);

  setUp(() {
    watcher = KakaoTalkReturnWatcher(grace: _grace);
    released = [];
  });

  tearDown(() => watcher.reset());

  test('카카오톡에 갔다 돌아와 응답이 없으면 한 번 알린다', () async {
    watcher.start(1);
    watcher.onAppPaused();
    resume();
    await _waitPastGrace();

    expect(released, [1]);
    expect(watcher.isReleased(1), isTrue);
  });

  test('대기 시간 안에 결과가 오면 알리지 않는다', () async {
    watcher.start(1);
    watcher.onAppPaused();
    resume();
    watcher.stop(1);
    await _waitPastGrace();

    expect(released, isEmpty);
  });

  test('앱을 떠난 적이 없으면(브라우저 로그인 등) 알리지 않는다', () async {
    watcher.start(1);
    resume();
    await _waitPastGrace();

    expect(released, isEmpty);
  });

  test('풀어 준 시도는 앱을 다시 오가도 반복해서 알리지 않는다 (Codex P3)', () async {
    watcher.start(1);
    watcher.onAppPaused();
    resume();
    await _waitPastGrace();

    watcher.onAppPaused();
    resume();
    await _waitPastGrace();

    expect(released, [1]);
  });

  test('풀어 준 뒤 애플 로그인을 시작하면 애플 왕복을 카카오 복귀로 보지 않는다 (Codex P1)',
      () async {
    watcher.start(1);
    watcher.onAppPaused();
    resume();
    await _waitPastGrace();
    expect(released, [1]);

    // 애플 로그인 시작
    watcher.reset();
    // 애플 인증창 왕복
    watcher.onAppPaused();
    resume();
    await _waitPastGrace();

    expect(released, [1]);
    expect(watcher.isReleased(1), isFalse);
  });

  test('대기 중에 애플 로그인을 시작하면 남은 타이머도 취소된다 (Codex P1)', () async {
    watcher.start(1);
    watcher.onAppPaused();
    resume();
    watcher.reset();
    await _waitPastGrace();

    expect(released, isEmpty);
  });

  test('이전 시도의 늦은 stop은 새 시도의 감시를 끄지 않는다', () async {
    watcher.start(1);
    watcher.start(2);
    watcher.stop(1);
    watcher.onAppPaused();
    resume();
    await _waitPastGrace();

    expect(released, [2]);
  });

  test('늦게 온 성공을 이어가면 해제 표시가 지워진다', () async {
    watcher.start(1);
    watcher.onAppPaused();
    resume();
    await _waitPastGrace();

    watcher.stop(1);
    watcher.clearRelease(1);

    expect(watcher.isReleased(1), isFalse);
  });
}
