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
class LoginPage extends ConsumerWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: switch (state.loginUiState) {
          LoginUiStateLoading() ||
          LoginUiStateSuccess() => const HapHapCircularProgressIndicator(),
          LoginUiStateIdle() || LoginUiStateFailure() => _LoginContent(
            onKakaoLoginClick: () =>
                ref.read(loginProvider.notifier).loginWithKakao(),
            // 애플 로그인 연동(`/api/v1/auth/apple`)은 아직 붙이지 않았다 — 버튼만 있다.
            onAppleLoginClick: () {},
          ),
        },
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
          const Spacer(),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('assets/images/logo_img.png', width: 48, height: 48),
              const SizedBox(width: 16),
              Image.asset(
                'assets/images/typo_logo.png',
                width: 206,
                height: 34,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            '합격 발표가 움직이는 순간',
            style: AppTextStyles.bodyMedium14.copyWith(
              color: AppColors.gray400,
            ),
          ),
          const Spacer(),
          // iOS 디자인: 안내 문구 → 16 → (위아래 10 패딩) 카카오 · 10 · 애플 버튼.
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
                const SizedBox(height: 10),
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
