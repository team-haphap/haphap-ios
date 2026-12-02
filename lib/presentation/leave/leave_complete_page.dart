import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/type/button_type.dart';
import '../../core/util/app_restart.dart';
import '../../core/widgets/button/haphap_basic_button.dart';

/// 탈퇴 완료 (Android `LeaveCompleteScreen.kt`에 대응).
class LeaveCompletePage extends StatelessWidget {
  const LeaveCompletePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 36, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '회원 탈퇴가 완료됐어요.',
                style: AppTextStyles.subtitleBold22.copyWith(
                  color: AppColors.gray800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '앞으로의 여정도 응원할게요.\n언제든 다시 만나요!',
                style: AppTextStyles.bodyMedium14.copyWith(
                  color: AppColors.gray500,
                ),
              ),
              const Spacer(flex: 132),
              // 디자인 콘텐츠 폭 320 중 210 — 화면 폭 비율로 크기를 맞춘다.
              Center(
                child: SizedBox(
                  width: 210,
                  height: 211,
                  child: Image.asset(
                    'assets/images/setting/leave_complete.png',
                    fit: BoxFit.contain,
                    cacheWidth: (210 * MediaQuery.devicePixelRatioOf(context))
                        .ceil(),
                  ),
                ),
              ),
              const Spacer(flex: 210),
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: HapHapBasicButton(
                  text: '완료',
                  textStyle: AppTextStyles.bodyBold18,
                  colorType: const HapHapButtonTypePrimary(),
                  onClick: restartAppToLogin,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
