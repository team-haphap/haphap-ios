import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'firebase_options.dart';

const _messageTitle = 'title';
const _messageBody = 'body';
const _messagePostingId = 'postingId';
const _channelId = 'haphap_default_channel';
const _channelName = '일반 알림';

/// Android `MainActivity.extractedPostingId`에 대응 — 알림을 눌러 들어온
/// 공고 ID. `NavigationPage`가 이 값을 보고 공고 상세로 보낸 뒤 null로 비운다.
final pendingPostingId = ValueNotifier<int?>(null);

final _localNotifications = FlutterLocalNotificationsPlugin();

/// Android `HapHapFirebaseMessagingService.kt` + `MainActivity`의 알림 관련
/// 부분에 대응한다.
///
/// - 앱이 켜져 있을 때 온 메시지는 로컬 알림으로 띄운다(Android는 항상 직접 띄움).
/// - 앱이 백그라운드/종료 상태일 때는 iOS가 APNs `alert` 페이로드로 직접 띄우고,
///   그 알림을 누르면 [pendingPostingId]로 공고 ID를 넘긴다.
/// - 토큰 갱신(`onNewToken`)은 API를 불러야 해서 `FcmTokenRefreshListener`가 맡는다.
class HapHapNotification {
  const HapHapNotification._();

  /// Firebase 초기화에 성공하면 true. `.env`에 Firebase 값이 없으면 false.
  static Future<bool> initialize() async {
    final options = haphapFirebaseOptions();
    if (options == null) {
      debugPrint('[FCM] .env에 FIREBASE_IOS_* 값이 없어 푸시를 끕니다.');
      return false;
    }

    try {
      await Firebase.initializeApp(options: options);
    } catch (e) {
      debugPrint('[FCM] Firebase 초기화 실패: $e');
      return false;
    }

    await _localNotifications.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        // 권한은 아래 requestPermission에서 한 번에 요청한다.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) =>
          _openPosting(response.payload),
    );

    final launchDetails = await _localNotifications
        .getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp ?? false) {
      _openPosting(launchDetails!.notificationResponse?.payload);
    }

    final messaging = FirebaseMessaging.instance;

    // Android `askNotificationPermission()` — 앱 시작 시 알림 권한 요청.
    await messaging.requestPermission();

    FirebaseMessaging.onMessage.listen(_showNotification);
    FirebaseMessaging.onMessageOpenedApp.listen(
      (message) => _openPosting(message.data[_messagePostingId]),
    );
    final initialMessage = await messaging.getInitialMessage();
    if (initialMessage != null) {
      _openPosting(initialMessage.data[_messagePostingId]);
    }

    return true;
  }

  static void _openPosting(Object? rawPostingId) {
    final postingId = int.tryParse('${rawPostingId ?? ''}');
    if (postingId != null) pendingPostingId.value = postingId;
  }

  /// Android `onMessageReceived` + `showNotification`에 대응. 서버가 data에
  /// 실어 보내는 title/body/postingId를 쓰되, APNs용 notification 페이로드로
  /// 온 경우도 받아준다.
  static Future<void> _showNotification(RemoteMessage message) async {
    final title = message.data[_messageTitle] ?? message.notification?.title;
    if (title == null) return;
    final body = message.data[_messageBody] ?? message.notification?.body;
    final postingId = message.data[_messagePostingId];

    await _localNotifications.show(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      payload: postingId?.toString(),
    );
  }
}
