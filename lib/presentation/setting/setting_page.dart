import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/util/app_restart.dart';
import '../../core/widgets/modal/haphap_dialog.dart';
import '../leave/leave_page.dart';
import 'setting_notifier.dart';
import 'widgets/setting_menu_item.dart';
import 'widgets/setting_section_divider.dart';
import 'widgets/setting_section_title.dart';
import 'widgets/setting_top_bar.dart';

/// 설정 (Android `SettingScreen.kt`에 대응).
class SettingPage extends ConsumerWidget {
  const SettingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(settingProvider.notifier);

    ref.listen(settingProvider, (previous, next) {
      if (next.isLoggedOut && previous?.isLoggedOut != true) {
        restartAppToLogin();
      }

      if (next.isLogoutDialogVisible &&
          previous?.isLogoutDialogVisible != true) {
        showHapHapDialog(
          context: context,
          content: '로그아웃 하시겠습니까?',
          onConfirmClick: () {
            Navigator.of(context).pop();
            notifier.onLogoutConfirm();
          },
        ).then((_) {
          if (ref.read(settingProvider).isLogoutDialogVisible) {
            notifier.onLogoutDialogDismiss();
          }
        });
      }
    });

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SettingTopBar(onBackClick: () => Navigator.of(context).pop()),
              const SizedBox(height: 16),
              const SettingSectionTitle(text: '계정'),
              const SizedBox(height: 12),
              const SettingMenuItem(text: '계정 정보'),
              const SettingSectionDivider(),
              const SettingSectionTitle(text: '서비스 안내'),
              const SizedBox(height: 12),
              const SettingMenuItem(text: '이용 약관'),
              const SettingMenuItem(text: '개인정보 처리 방침'),
              const SettingMenuItem(text: '커뮤니티 운영 정책'),
              const SettingMenuItem(text: '문의하기'),
              const SettingSectionDivider(),
              SettingMenuItem(
                text: '로그아웃',
                textColor: AppColors.subRed,
                onClick: notifier.onLogoutClick,
              ),
              SettingMenuItem(
                text: '회원 탈퇴',
                onClick: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const LeavePage())),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
