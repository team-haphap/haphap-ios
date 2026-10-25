import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kakao_flutter_sdk_user/kakao_flutter_sdk_user.dart';

import 'core/constants/app_colors.dart';
import 'core/fcm/fcm_token_refresh_listener.dart';
import 'core/fcm/haphap_notification.dart';
import 'core/network/session_expired_notifier.dart';
import 'core/util/app_restart.dart';
import 'core/widgets/toast/haphap_toast_trigger.dart';
import 'presentation/login/login_page.dart';
import 'presentation/splash/splash_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load();
  KakaoSdk.init(nativeAppKey: dotenv.env['KAKAO_NATIVE_APP_KEY']);
  await HapHapNotification.initialize();

  runApp(const HapHapRoot());
}

/// Android `MainScreen.kt`의 `sessionExpiredEvent` 수집에 대응 — 세션이
/// 만료되면 로그인 화면으로 보낸다. 로그아웃/탈퇴도 [restartAppToLogin]으로
/// 같은 경로를 탄다.
class HapHapRoot extends StatefulWidget {
  const HapHapRoot({super.key});

  @override
  State<HapHapRoot> createState() => _HapHapRootState();
}

class _HapHapRootState extends State<HapHapRoot> {
  late final StreamSubscription<void> _sessionExpiredSubscription;

  @override
  void initState() {
    super.initState();
    _sessionExpiredSubscription = sessionExpiredNotifier.event.listen(
      (_) => restartAppToLogin(),
    );
  }

  @override
  void dispose() {
    _sessionExpiredSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: appRestartGeneration,
      builder: (context, generation, _) => ProviderScope(
        key: ValueKey(generation),
        child: MyApp(
          home: generation == 0 ? const SplashPage() : const LoginPage(),
        ),
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.home});

  final Widget home;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HAP HAP',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary500),
        useMaterial3: true,
      ),
      builder: (context, child) =>
          FcmTokenRefreshListener(child: HapHapToastHost(child: child!)),
      home: home,
    );
  }
}
