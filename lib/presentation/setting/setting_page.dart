import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/util/app_restart.dart';
import '../../core/widgets/modal/haphap_dialog.dart';
import '../../core/widgets/toast/haphap_toast_trigger.dart';
import '../../core/widgets/toast/haphap_toast_visuals.dart';
import '../leave/leave_page.dart';
import 'account/account_page.dart';
import 'setting_notifier.dart';
import 'setting_riverpod.dart';
import 'widgets/setting_menu_item.dart';
import 'widgets/setting_section_divider.dart';
import 'widgets/setting_section_title.dart';
import 'widgets/setting_top_bar.dart';

class SettingPage extends ConsumerWidget {
  const SettingPage({super.key});

  Future<void> _openSupport(WidgetRef ref) async {
    try {
      final opened = await ref.read(supportMailLauncherProvider)();
      if (!opened && ref.context.mounted) _showMailFailure();
    } catch (_) {
      if (ref.context.mounted) _showMailFailure();
    }
  }

  void _showMailFailure() => showHapHapToast(
    const HapHapToastVisuals(
      message: '이메일 앱을 열 수 없어요. haphapkr@gmail.com으로 문의해주세요.',
      isAlarm: false,
    ),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(settingProvider);
    final notifier = ref.read(settingProvider.notifier);
    final isLoading = state.settingUiState == SettingUiState.loading;

    ref.listen(settingProvider, (previous, next) {
      if (next.isLoggedOut && previous?.isLoggedOut != true) {
        restartAppToLogin();
      }
      if (next.isLogoutDialogVisible &&
          previous?.isLogoutDialogVisible != true) {
        showDialog<void>(
          context: context,
          barrierDismissible: false,
          barrierColor: AppColors.dim20,
          builder: (dialogContext) => HapHapDialog(
            content: '로그아웃 하시겠습니까?',
            onDismiss: () => Navigator.of(dialogContext).pop(),
            onConfirmClick: () {
              Navigator.of(dialogContext).pop();
              notifier.onLogoutConfirm();
            },
          ),
        ).then((_) {
          if (context.mounted &&
              ref.read(settingProvider).isLogoutDialogVisible) {
            notifier.onLogoutDialogDismiss();
          }
        });
      }
    });

    return PopScope(
      canPop: !isLoading,
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: AbsorbPointer(
            absorbing: isLoading,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SettingTopBar(onBackClick: () => Navigator.of(context).pop()),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 16),
                          const SettingSectionTitle(text: '계정'),
                          const SizedBox(height: 12),
                          SettingMenuItem(
                            text: '계정 정보',
                            onClick: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const AccountPage(),
                              ),
                            ),
                          ),
                          const SettingSectionDivider(),
                          const SettingSectionTitle(text: '서비스 안내'),
                          const SizedBox(height: 12),
                          // 화면설계서에서 서비스 정책 링크는 보완 예정이다.
                          const SettingMenuItem(text: '이용약관 (임시)'),
                          const SettingMenuItem(text: '개인정보 처리 방침 (임시)'),
                          const SettingMenuItem(text: '커뮤니티 운영 정책 (임시)'),
                          SettingMenuItem(
                            text: '문의하기',
                            onClick: () => _openSupport(ref),
                          ),
                          const SettingSectionDivider(),
                          SettingMenuItem(
                            text: '로그아웃',
                            textColor: AppColors.subRed,
                            onClick: notifier.onLogoutClick,
                          ),
                          SettingMenuItem(
                            text: '회원 탈퇴',
                            onClick: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const LeavePage(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
