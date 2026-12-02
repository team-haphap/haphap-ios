import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/type/button_type.dart';
import '../../../core/util/result.dart';
import '../../../core/widgets/button/haphap_basic_button.dart';
import '../../../core/widgets/toast/toast_bottom_inset.dart';
import '../../mypage/mypage_riverpod.dart';

/// 제출 완료 (Android `PassCertificationCompleteScreen.kt`에 대응).
/// [완료]: 남은 반려 건이 있으면 목록(false), 없으면 마이페이지(true)로.
class PassCertificationCompletePage extends ConsumerStatefulWidget {
  const PassCertificationCompletePage({super.key});

  @override
  ConsumerState<PassCertificationCompletePage> createState() =>
      _PassCertificationCompletePageState();
}

class _PassCertificationCompletePageState
    extends ConsumerState<PassCertificationCompletePage> {
  var _isChecking = false;

  Future<void> _onCompleteClick() async {
    if (_isChecking) return;
    _isChecking = true;
    final result = await ref
        .read(passCertificationRepositoryProvider)
        .getRejectedCertifications();
    if (!mounted) return;
    // 확인에 실패하면 목록으로 돌아간다(Android와 동일).
    final hasRemaining = switch (result) {
      Ok(:final value) => value.isNotEmpty,
      Err() => true,
    };
    Navigator.of(context).pop(!hasRemaining);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 36, 20, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '제출이 완료되었어요!',
                        style: AppTextStyles.subtitleBold22.copyWith(
                          color: AppColors.gray800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '소중한 결과를 등록해주셔서 감사해요.\n결과는 알림으로 알려드릴게요.',
                        style: AppTextStyles.bodyMedium14.copyWith(
                          color: AppColors.gray500,
                        ),
                      ),
                      const Spacer(flex: 136),
                      Center(
                        child: Image.asset(
                          'assets/images/register/img_register_check.png',
                          width: 210,
                          height: 210,
                        ),
                      ),
                      const Spacer(flex: 210),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                child: ToastBottomInset(
                  child: HapHapBasicButton(
                    text: '완료',
                    textStyle: AppTextStyles.bodyBold18,
                    colorType: const HapHapButtonTypePrimary(),
                    onClick: _onCompleteClick,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
