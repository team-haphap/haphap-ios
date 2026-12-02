import 'package:flutter/foundation.dart';

import '../fcm/haphap_notification.dart';

/// 앱을 "로그인 화면부터" 다시 시작시키는 신호.
///
/// Android는 로그아웃/탈퇴/세션 만료 시 백스택을 비우면서 각 화면의
/// ViewModel도 함께 사라진다. Riverpod의 Notifier는 ProviderScope에 계속
/// 살아있으므로, `main.dart`가 이 값이 바뀔 때마다 ProviderScope를 새로
/// 만들어 이전 사용자의 상태가 남지 않게 한다.
final appRestartGeneration = ValueNotifier<int>(0);

void restartAppToLogin() {
  pendingNotification.value = null;
  appRestartGeneration.value++;
}
