import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/fcm/haphap_notification.dart';
import '../../core/fcm/notification_destination.dart';
import '../../core/util/result.dart';
import '../../core/widgets/haphap_nav_bar.dart';
import '../../core/widgets/toast/toast_bottom_inset.dart';
import '../calendar/calendar_page.dart';
import '../home/home_page.dart';
import '../jobdetail/job_detail_page.dart';
import '../mypage/mypage_riverpod.dart';
import '../joblist/job_list_page.dart';
import '../passcard/detail/pass_card_detail_page.dart';
import '../passcertification/complete/pass_certification_complete_page.dart';
import '../passcertification/detail/pass_certification_detail_page.dart';
import 'community_coming_soon_page.dart';
import '../register/register_page.dart';
import 'navigation_riverpod.dart';

const _tabTransitionDuration = Duration(milliseconds: 700);
const _bottomBarTransitionDuration = Duration(milliseconds: 300);

/// 5개 탭(홈/리스트/등록/캘린더/커뮤니티)을 호스팅한다.
class NavigationPage extends ConsumerStatefulWidget {
  const NavigationPage({super.key});

  @override
  ConsumerState<NavigationPage> createState() => _NavigationPageState();
}

class _NavigationPageState extends ConsumerState<NavigationPage> {
  @override
  void initState() {
    super.initState();
    pendingNotification.addListener(_openPendingNotification);
    // 로그인 전에 알림을 눌렀다면 메인 화면이 뜬 지금 이동한다.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _openPendingNotification(),
    );
  }

  @override
  void dispose() {
    pendingNotification.removeListener(_openPendingNotification);
    super.dispose();
  }

  Future<void> _openPendingNotification() async {
    final destination = pendingNotification.value;
    if (!mounted || destination == null) return;
    pendingNotification.value = null;
    await openNotificationDestination(
      Navigator.of(context),
      ProviderScope.containerOf(context, listen: false),
      destination,
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentTab = ref.watch(navigationProvider);

    // Android `MainAppState.navigate`는 탭을 옮길 때 이전 탭 화면을 백스택에서
    // 지운다(popUpTo inclusive). 그래서 현재 탭 하나만 그리고, 탭을 떠나면 그
    // 화면의 상태(autoDispose)도 함께 사라진다. 홈은 세션 캐시를 별도로 유지한다.
    final page = switch (currentTab) {
      AppNavTab.home => const HomePage(),
      AppNavTab.list => const JobListPage(),
      AppNavTab.register => const RegisterPage(),
      AppNavTab.calendar => const CalendarPage(),
      AppNavTab.my => const CommunityComingSoonPage(),
    };

    /// Android `MainScreen.kt`의 `isBottomBarVisible`에 대응 — 등록 탭은
    /// 자체 하단 CTA 버튼을 쓰므로 공용 5탭 바를 숨긴다.
    final isBottomBarVisible = currentTab != AppNavTab.register;

    // Scaffold는 bottomNavigationBar가 있으면(숨김용 SizedBox.shrink 포함)
    // body의 하단 안전영역(홈 인디케이터)을 지운다. 바텀 바를 숨기는 등록
    // 탭에서는 그 값을 되살려야 CTA 버튼이 홈 인디케이터 위로 올라온다.
    final outerMediaQuery = MediaQuery.of(context);

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        bottom: false,
        // Android `MainNavHost`의 화면 전환(fadeIn/fadeOut 700ms)에 대응.
        child: AnimatedSwitcher(
          duration: _tabTransitionDuration,
          switchInCurve: Curves.fastOutSlowIn,
          switchOutCurve: Curves.fastOutSlowIn,
          layoutBuilder: (current, previous) =>
              Stack(fit: StackFit.expand, children: [...previous, ?current]),
          child: KeyedSubtree(
            key: ValueKey(currentTab),
            child: isBottomBarVisible
                ? page
                : Builder(
                    builder: (context) => MediaQuery(
                      data: MediaQuery.of(context).copyWith(
                        padding: MediaQuery.paddingOf(
                          context,
                        ).copyWith(bottom: outerMediaQuery.padding.bottom),
                        viewPadding: MediaQuery.viewPaddingOf(
                          context,
                        ).copyWith(bottom: outerMediaQuery.viewPadding.bottom),
                      ),
                      child: page,
                    ),
                  ),
          ),
        ),
      ),
      // Android `MainBottomBar`의 AnimatedVisibility(fade + 아래로 slide)에 대응.
      bottomNavigationBar: AnimatedSwitcher(
        duration: _bottomBarTransitionDuration,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        child: isBottomBarVisible
            ? SafeArea(
                key: const ValueKey('bottomBar'),
                top: false,
                // QA 시트 '토스트 위치' — 탭 화면의 토스트가 하단 탭 바와 겹치지
                // 않도록 탭 바 높이(시스템 하단 영역 제외)만큼 띄운다.
                child: ToastBottomInset(
                  child: HapHapNavBar(
                    currentTab: currentTab,
                    onTabSelected: (tab) =>
                        ref.read(navigationProvider.notifier).setTab(tab),
                  ),
                ),
              )
            : const SizedBox.shrink(),
      ),
    );
  }
}

Future<void> openNotificationDestination(
  NavigatorState navigator,
  ProviderContainer container,
  NotificationDestination notification, {
  bool animate = true,
}) async {
  // 종류 없이 등록 번호만 온 알림은 서버의 지금 상태로 갈 곳을 정한다.
  final destination = notification is CertificationNotification
      ? await resolveCertificationNotification(
          container,
          notification.registrationId,
        )
      : notification;
  if (destination == null || !navigator.mounted) return;

  final page = switch (destination) {
    PostingNotification(:final postingId, :final stageId) => JobDetailPage(
      postingId: postingId,
      initialStageId: stageId,
    ),
    CardNotification(:final registrationId) => PassCardDetailPage(
      registrationId: registrationId,
      isCelebration: true,
    ),
    RejectionNotification(:final registrationId) ||
    CertificationNotification(
      :final registrationId,
    ) => PassCertificationDetailPage(registrationId: registrationId),
  };
  final submitted = await navigator.push<bool>(
    animate
        ? MaterialPageRoute<bool>(builder: (_) => page)
        : PageRouteBuilder<bool>(
            pageBuilder: (_, _, _) => page,
            transitionDuration: Duration.zero,
          ),
  );
  if (navigator.mounted && submitted == true) {
    await navigator.push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => const PassCertificationCompletePage(),
      ),
    );
  }
}

/// 재제출이 필요한 반려 건이면 반려 화면, 승인돼 합격카드가 있으면 합격카드,
/// 둘 다 아니면(검토 중·기한 지남·조회 실패) 이동하지 않는다.
Future<NotificationDestination?> resolveCertificationNotification(
  ProviderContainer container,
  int registrationId,
) async {
  final rejected = await container
      .read(passCertificationRepositoryProvider)
      .getRejectedCertifications();
  if (rejected case Ok(
    :final value,
  ) when value.any((item) => item.id == registrationId)) {
    return RejectionNotification(registrationId);
  }
  final card = await container
      .read(passCardRepositoryProvider)
      .getPassCardDetail(registrationId);
  if (card is Ok) return CardNotification(registrationId);
  return null;
}
