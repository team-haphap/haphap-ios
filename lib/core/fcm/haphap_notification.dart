import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'firebase_options.dart';
import 'notification_destination.dart';

const _messageTitle = 'title';
const _messageBody = 'body';
const _channelId = 'haphap_default_channel';
const _channelName = '일반 알림';

final pendingNotification = ValueNotifier<NotificationDestination?>(null);

final _localNotifications = FlutterLocalNotificationsPlugin();
var _notificationId = DateTime.now().millisecondsSinceEpoch ~/ 1000;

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
          _open(NotificationDestination.fromPayload(response.payload)),
    );

    final launchDetails = await _localNotifications
        .getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp ?? false) {
      _open(
        NotificationDestination.fromPayload(
          launchDetails!.notificationResponse?.payload,
        ),
      );
    }

    final messaging = FirebaseMessaging.instance;

    // Android `askNotificationPermission()` — 앱 시작 시 알림 권한 요청.
    await messaging.requestPermission();

    FirebaseMessaging.onMessage.listen(_showNotification);
    FirebaseMessaging.onMessageOpenedApp.listen(_openRemote);
    final initialMessage = await messaging.getInitialMessage();
    if (initialMessage != null) _openRemote(initialMessage);

    return true;
  }

  static void _openRemote(RemoteMessage message) {
    _open(
      NotificationDestination.fromData(
        message.data,
        title: message.notification?.title,
      ),
    );
  }

  static void _open(NotificationDestination? destination) {
    if (destination != null) pendingNotification.value = destination;
  }

  static Future<void> _showNotification(RemoteMessage message) async {
    final title = message.data[_messageTitle] ?? message.notification?.title;
    if (title == null) return;
    final body = message.data[_messageBody] ?? message.notification?.body;
    final payload = jsonEncode({...message.data, _messageTitle: title});

    await _localNotifications.show(
      id: ++_notificationId,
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
      payload: payload,
    );
  }
}
