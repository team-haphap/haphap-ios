import 'package:firebase_app_installations/firebase_app_installations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

const _apnsTokenRetryCount = 10;
const _apnsTokenRetryDelay = Duration(milliseconds: 500);

/// Android `FirebaseMessagingManager.kt`에 대응. 실패하면 예외 대신 null을
/// 돌려준다(Android와 동일).
class FirebaseMessagingManager {
  const FirebaseMessagingManager();

  bool get _isFirebaseReady => Firebase.apps.isNotEmpty;

  Future<String?> getFcmToken() async {
    if (!_isFirebaseReady) return null;
    try {
      // iOS는 APNs 토큰이 먼저 발급돼야 FCM 토큰을 받을 수 있다.
      if (defaultTargetPlatform == TargetPlatform.iOS &&
          !await _waitForApnsToken()) {
        debugPrint('[FCM] APNs 토큰이 없어 FCM 토큰을 받지 못했습니다.');
        return null;
      }
      // 새 register()/onRegistered는 FCM 토큰이 아니라 Installation ID 기반
      // direct-send용이다. 서버는 Android와 같은 FCM 토큰 방식을 쓰므로 유지한다.
      // ignore: deprecated_member_use
      final token = await FirebaseMessaging.instance.getToken();
      debugPrint('[FCM] 토큰 : $token');
      return token;
    } catch (e) {
      debugPrint('[FCM] FCM Token 불러오기 실패했습니다. $e');
      return null;
    }
  }

  Future<String?> getInstallationId() async {
    if (!_isFirebaseReady) return null;
    try {
      final installationId = await FirebaseInstallations.instance.getId();
      debugPrint('[FCM] device ID : $installationId');
      return installationId;
    } catch (e) {
      debugPrint('[FCM] FireBaseInstallations id 불러오기 실패했습니다 : $e');
      return null;
    }
  }

  Future<bool> _waitForApnsToken() async {
    for (var i = 0; i < _apnsTokenRetryCount; i++) {
      if (await FirebaseMessaging.instance.getAPNSToken() != null) return true;
      await Future<void>.delayed(_apnsTokenRetryDelay);
    }
    return false;
  }
}
