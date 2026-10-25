import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'fcm_riverpod.dart';

/// Android `HapHapFirebaseMessagingService.onNewToken`에 대응 — FCM 토큰이
/// 바뀌면 서버에 다시 등록한다. API 호출에 Provider가 필요해서 ProviderScope
/// 안쪽(`MaterialApp.builder`)에 둔다.
class FcmTokenRefreshListener extends ConsumerStatefulWidget {
  const FcmTokenRefreshListener({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<FcmTokenRefreshListener> createState() =>
      _FcmTokenRefreshListenerState();
}

class _FcmTokenRefreshListenerState
    extends ConsumerState<FcmTokenRefreshListener> {
  StreamSubscription<String>? _subscription;

  @override
  void initState() {
    super.initState();
    if (Firebase.apps.isEmpty) return;
    // getToken과 같은 이유로 FCM 토큰 기반 API를 유지한다
    // (firebase_messaging_manager.dart 참고).
    // ignore: deprecated_member_use
    _subscription = FirebaseMessaging.instance.onTokenRefresh.listen(
      (token) => ref.read(alarmRepositoryProvider).updateFcmToken(token),
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
