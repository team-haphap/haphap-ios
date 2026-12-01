import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/extensions/navigator_ext.dart';
import '../../core/widgets/circular_progress_indicator/haphap_circular_progress_indicator.dart';
import '../../core/widgets/toast/toast_bottom_inset.dart';
import '../navigation/navigation_page.dart';
import '../signup_complete/signup_complete_page.dart';
import 'login_notifier.dart';
import 'login_riverpod.dart';
import 'widgets/apple_login_button.dart';
import 'widgets/kakao_login_button.dart';

/// 회원가입 및 로그인 화면 (Android `LoginScreen.kt`에 대응)
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    // 카카오톡 앱전환 중 멈춘 채로 사용자가 돌아오는 경우를 감지한다.
    _lifecycleListener = AppLifecycleListener(
      onPause: () => ref.read(loginProvider.notifier).onAppPaused(),
      onResume: () => ref.read(loginProvider.notifier).onAppResumed(),
    );
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(loginProvider);

    ref.listen(loginProvider, (previous, next) {
      final wasSuccess = previous?.loginUiState is LoginUiStateSuccess;
      if (next.loginUiState is LoginUiStateSuccess && !wasSuccess) {
        Navigator.of(context).pushAndClearBackStack(
          next.isNewUser
              ? SignupCompletePage(userName: next.userName!)
              : const NavigationPage(),
        );
      }
    });

    final isLoading = switch (state.loginUiState) {
      LoginUiStateLoading() || LoginUiStateSuccess() => true,
      LoginUiStateIdle() || LoginUiStateFailure() => false,
    };

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        // 로딩 중에도 버튼 영역(ToastBottomInset)을 트리에 남겨 둔다.
        // 빼 버리면 실패 토스트가 뜨는 순간 높이를 잴 수 없어 토스트가
        // 버튼을 덮는다(QA SIGN003).
        child: Stack(
          children: [
            Visibility.maintain(
              visible: !isLoading,
              child: IgnorePointer(
                ignoring: isLoading,
                child: _LoginContent(
                  onKakaoLoginClick: () =>
                      ref.read(loginProvider.notifier).loginWithKakao(),
                  onAppleLoginClick: () =>
                      ref.read(loginProvider.notifier).loginWithApple(),
                ),
              ),
            ),
            if (isLoading)
              const Positioned.fill(child: HapHapCircularProgressIndicator()),
          ],
        ),
      ),
    );
  }
}

class _LoginContent extends StatelessWidget {
  const _LoginContent({
    required this.onKakaoLoginClick,
    required this.onAppleLoginClick,
  });

  final VoidCallback onKakaoLoginClick;
  final VoidCallback onAppleLoginClick;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // iOS 디자인 '회원가입 및 로그인 화면_애플': 상태바 아래 253 → 로고 →
          // 199 → 안내 문구. 화면 높이에 따라 같은 비율로 나눈다.
          const Spacer(flex: 253),
          // service_logo 269×50 — 로고 48×48, 16 띄우고 타이포 206×34(위 9).
          SizedBox(
            height: 50,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset(
                  'assets/images/logo_img.png',
                  width: 48,
                  height: 48,
                ),
                const SizedBox(width: 16),
                Padding(
                  padding: const EdgeInsets.only(top: 9),
                  child: Image.asset(
                    'assets/images/typo_logo.png',
                    width: 206,
                    height: 34,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            '합격 발표가 움직이는 순간',
            style: AppTextStyles.bodyMedium14.copyWith(
              color: AppColors.gray400,
            ),
          ),
          const Spacer(flex: 199),
          // iOS 디자인: 안내 문구 → 16 → (위아래 10 패딩) 카카오 · 16 · 애플 버튼.
          Text(
            '회원 서비스 이용을 위해 로그인해주세요.',
            style: AppTextStyles.captionRegular10.copyWith(
              color: AppColors.gray600,
            ),
          ),
          const SizedBox(height: 26),
          ToastBottomInset(
            child: Column(
              children: [
                KakaoLoginButton(onPressed: onKakaoLoginClick),
                const SizedBox(height: 16),
                AppleLoginButton(onPressed: onAppleLoginClick),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
