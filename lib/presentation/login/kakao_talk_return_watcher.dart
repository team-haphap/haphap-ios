import 'dart:async';

/// 카카오톡에서 앱으로 돌아온 뒤 로딩을 풀기 전까지 SDK 콜백을 기다리는 시간.
/// 이 시간이 지나도 시도 자체는 버리지 않으므로, 콜백이 늦게 오면 로그인은
/// 그대로 이어진다.
const kakaoTalkReturnGrace = Duration(seconds: 3);

/// 카카오톡 앱전환 로그인 중, 사용자가 응답 없이 앱으로 돌아온 것을 감지한다.
///
/// 오프라인 등으로 카카오톡이 멈춰 사용자가 직접 돌아오면 SDK 콜백이 오지 않아
/// 무한로딩에 빠진다(QA SIGN005/LOG004). 감시 상태는 항상 한 시도 번호에
/// 묶여 있어서, 다른 시도(새 카카오 시도나 애플 로그인)가 시작되면 [reset]이나
/// [start]로 정리되고 이전 시도의 늦은 [stop]은 새 감시를 건드리지 않는다.
class KakaoTalkReturnWatcher {
  KakaoTalkReturnWatcher({this.grace = kakaoTalkReturnGrace});

  final Duration grace;

  /// 지금 카카오톡 결과를 기다리는 시도 번호.
  int? _watchingAttempt;

  /// 기다리는 동안 앱이 백그라운드(카카오톡)로 나갔는지.
  bool _leftApp = false;

  /// 응답이 없어 로딩을 풀어 준 시도 번호. 감시가 끝난 뒤에도 남아서,
  /// 그 시도의 늦은 실패가 토스트를 다시 띄우거나 폴백하지 않게 한다.
  int? _releasedAttempt;

  Timer? _timer;

  /// [attempt]가 카카오톡으로 넘어가기 직전에 호출한다.
  void start(int attempt) {
    _timer?.cancel();
    _watchingAttempt = attempt;
    _leftApp = false;
    _releasedAttempt = null;
  }

  /// [attempt]의 카카오톡 결과가 왔을 때(성공/실패 모두) 호출한다.
  /// 이미 다른 시도를 감시 중이면 아무것도 하지 않는다.
  void stop(int attempt) {
    if (_watchingAttempt != attempt) return;
    _timer?.cancel();
    _watchingAttempt = null;
    _leftApp = false;
  }

  void onAppPaused() {
    if (_watchingAttempt != null) _leftApp = true;
  }

  /// 카카오톡에 갔다 돌아왔는데 [grace] 안에 결과가 없으면
  /// [onNoResponse]를 한 번 호출한다. 이미 풀어 준 시도는 다시 알리지 않는다.
  void onAppResumed(void Function(int attempt) onNoResponse) {
    final attempt = _watchingAttempt;
    if (attempt == null || !_leftApp || _releasedAttempt == attempt) return;
    _timer?.cancel();
    _timer = Timer(grace, () {
      if (_watchingAttempt != attempt) return;
      _releasedAttempt = attempt;
      onNoResponse(attempt);
    });
  }

  bool isReleased(int attempt) => _releasedAttempt == attempt;

  /// 풀어 준 시도의 콜백이 늦게 와서 로그인을 이어갈 때 호출한다.
  void clearRelease(int attempt) {
    if (_releasedAttempt == attempt) _releasedAttempt = null;
  }

  /// 다른 로그인을 시작하거나 notifier가 폐기될 때 모든 감시를 정리한다.
  void reset() {
    _timer?.cancel();
    _watchingAttempt = null;
    _leftApp = false;
    _releasedAttempt = null;
  }
}
