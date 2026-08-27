import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/widgets/haphap_nav_bar.dart';
import '../calendar/calendar_page.dart';
import '../home/home_page.dart';
import '../joblist/job_list_page.dart';
import '../mypage/mypage_page.dart';
import '../register/register_page.dart';
import '../register/register_riverpod.dart';
import 'navigation_riverpod.dart';

/// 5개 탭(홈/리스트/등록/캘린더/마이)을 호스팅한다.
class NavigationPage extends ConsumerWidget {
  const NavigationPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTab = ref.watch(navigationProvider);

    /// JobDetail의 "등록하기"로 들어온 경우에만 값이 있다. [RegisterPage]는
    /// 이 값이 바뀔 때마다 새로운 family 인스턴스로 다시 빌드된다.
    final registerJobId = ref.watch(registerEntryJobIdProvider);

    final pages = <AppNavTab, Widget>{
      AppNavTab.home: const HomePage(),
      AppNavTab.list: const JobListPage(),
      AppNavTab.register: RegisterPage(jobId: registerJobId),
      AppNavTab.calendar: const CalendarPage(),
      AppNavTab.my: const MyPagePage(),
    };

    /// Android `MainScreen.kt`의 `isBottomBarVisible`에 대응 — 등록 탭은
    /// 자체 하단 CTA 버튼을 쓰므로 공용 5탭 바를 숨긴다.
    final isBottomBarVisible = currentTab != AppNavTab.register;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: AppNavTab.values.indexOf(currentTab),
          children: AppNavTab.values.map((tab) => pages[tab]!).toList(),
        ),
      ),
      bottomNavigationBar: isBottomBarVisible
          ? SafeArea(
              top: false,
              child: HapHapNavBar(
                currentTab: currentTab,
                onTabSelected: (tab) {
                  // 하단 탭을 직접 누르면 등록 화면은 항상 빈 상태로
                  // 시작한다 (jobId 미리 선택은 JobDetail 진입 시에만).
                  if (tab == AppNavTab.register) {
                    ref.read(registerEntryJobIdProvider.notifier).state = null;
                  }
                  ref.read(navigationProvider.notifier).setTab(tab);
                },
              ),
            )
          : null,
    );
  }
}
