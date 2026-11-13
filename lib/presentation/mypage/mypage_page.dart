import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/widgets/haphap_nav_bar.dart';
import '../navigation/navigation_riverpod.dart';
import '../setting/setting_page.dart';
import 'mypage_riverpod.dart';
import 'widgets/mypage_profile_card.dart';
import 'widgets/mypage_top_bar.dart';
import 'widgets/mypage_top_section.dart';

/// 마이페이지 (Android `MyPageScreen.kt`에 대응).
class MyPagePage extends ConsumerWidget {
  const MyPagePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(myPageProvider);

    return Scaffold(
      backgroundColor: AppColors.white,
      // SafeArea는 Scaffold 안쪽에 둬야 상태바·홈 인디케이터 영역도 흰 배경이 된다.
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MyPageTopBar(
              // Android `NavigateToHome`(백스택 비우고 홈으로) — 여기선 탭 전환.
              onBackClick: () {
                if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                } else {
                  ref.read(navigationProvider.notifier).setTab(AppNavTab.home);
                }
              },
              onSettingClick: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const SettingPage())),
            ),
            const SizedBox(height: 20),
            MyPageTopSection(nameText: state.nameText),
            const SizedBox(height: 42),
            MyPageProfileCard(
              profileImage: state.profileUrl,
              nickNameText: state.nickNameText,
              emailText: state.emailText,
            ),
          ],
        ),
      ),
    );
  }
}
