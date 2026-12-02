import 'dart:ui';

import '../../../core/constants/app_colors.dart';

/// Android `PassCertificationType.kt` + `PassCertificationStyle.kt`에 대응.
/// 마이페이지의 합격 인증 반려/승인 카드.
enum PassCertificationType {
  rejected(
    iconAsset: 'assets/icons/mypage/icn_my_alert_15.svg',
    emptyTitle: '반려된 합격 인증\n내역이 아직 없어요.',
    activeDescription: '다시 제출해주세요',
    emptyDescription: '반려 내역이 아직 없어요',
    buttonText: '제출하러 가기',
    disabledToastMessage: '반려된 합격 인증 내역이 없어요.',
    pointColor: AppColors.subRed,
    backgroundColor: AppColors.subRed2,
    activeButtonColor: AppColors.subRed,
  ),
  approved(
    iconAsset: 'assets/icons/mypage/icn_my_check_15.svg',
    emptyTitle: '합격 인증이\n아직 없어요.',
    activeDescription: '합격카드를 보러가세요',
    emptyDescription: '합격카드가 아직 없어요',
    buttonText: '합격카드 보러가기',
    disabledToastMessage: '승인된 합격 인증 내역이 없어요.',
    pointColor: AppColors.primary500,
    backgroundColor: AppColors.sub100,
    activeButtonColor: AppColors.primary100,
  );

  const PassCertificationType({
    required this.iconAsset,
    required this.emptyTitle,
    required this.activeDescription,
    required this.emptyDescription,
    required this.buttonText,
    required this.disabledToastMessage,
    required this.pointColor,
    required this.backgroundColor,
    required this.activeButtonColor,
  });

  final String iconAsset;
  final String emptyTitle;
  final String activeDescription;
  final String emptyDescription;
  final String buttonText;
  final String disabledToastMessage;
  final Color pointColor;
  final Color backgroundColor;
  final Color activeButtonColor;

  String activeTitle(int count) => switch (this) {
    rejected => '합격 인증 $count건이\n반려됐어요.',
    approved => '합격 인증 $count건이\n승인됐어요',
  };
}
