import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/extensions/navigator_ext.dart';
import '../../core/fcm/haphap_notification.dart';
import '../login/login_page.dart';
import '../navigation/navigation_page.dart';
import '../passcard/detail/pass_card_detail_page.dart';
import '../passcard/storage/pass_card_storage_page.dart';
import 'splash_riverpod.dart';

/// 스플래시 화면 (Android `SplashScreen.kt`에 대응)
class SplashPage extends ConsumerWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(splashProvider, (previous, next) {
      if (next.isLoggedIn == null) return;
      final navigator = Navigator.of(context);
      if (!next.isLoggedIn!) {
        navigator.pushAndClearBackStack(const LoginPage());
        return;
      }

      final notification = pendingNotification.value;
      pendingNotification.value = null;
      navigator.pushAndClearBackStack(const NavigationPage());
      if (notification != null) {
        openNotificationDestination(
          navigator,
          ProviderScope.containerOf(context, listen: false),
          notification,
          animate: false,
        );
        return;
      }

      final registrationId = next.registrationId;
      final Widget? destination = registrationId != null
          ? PassCardDetailPage(
              registrationId: registrationId,
              isCelebration: true,
            )
          : next.openPassCardStorage
          ? const PassCardStoragePage()
          : null;
      if (destination != null) {
        navigator.push(
          PageRouteBuilder<void>(
            transitionDuration: Duration.zero,
            pageBuilder: (_, _, _) => destination,
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: AppColors.white,
      // iOS 디자인 '스플래시'(360×780): 문구 아래 끝이 화면 맨 아래에서 44,
      // 로고는 상태바 아래 ~ 타이포 위 공간을 249:258로 나눈 자리(위 295).
      // 네이티브 LaunchScreen.storyboard도 같은 값으로 맞춰 두었다.
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 44),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Spacer(flex: 249),
                // iOS 디자인 '스플래시' logo_img 121×129 (원본 360×384 비율).
                Image.asset(
                  'assets/images/logo_img.png',
                  width: 121,
                  height: 129,
                ),
                const Spacer(flex: 258),
                Image.asset(
                  'assets/images/typo_logo.png',
                  width: 144,
                  height: 22,
                ),
                const SizedBox(height: 12),
                Text(
                  '합격 발표가 움직이는 순간',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyRegular14.copyWith(
                    color: AppColors.gray400,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
