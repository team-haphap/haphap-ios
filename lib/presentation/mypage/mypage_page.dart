import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/widgets/error/haphap_error_view.dart';
import '../../core/widgets/refresh/haphap_pull_refresh.dart';
import '../../core/widgets/haphap_nav_bar.dart';
import '../../core/widgets/toast/haphap_toast_trigger.dart';
import '../../core/widgets/toast/haphap_toast_visuals.dart';
import '../jobdetail/job_detail_page.dart';
import '../myapplication/my_application_page.dart';
import '../passcard/detail/pass_card_detail_page.dart';
import '../passcard/storage/pass_card_storage_page.dart';
import '../passcertification/pass_certification_page.dart';
import '../scrap/scrap_list_page.dart';
import '../setting/setting_page.dart';
import 'mypage_navigation.dart';
import 'mypage_riverpod.dart';
import 'profile/profile_page.dart';
import 'type/pass_certification_type.dart';
import 'widgets/mypage_announcement_banner.dart';
import 'widgets/mypage_application_section.dart';
import 'widgets/mypage_menu_item.dart';
import 'widgets/mypage_pass_certification_card.dart';
import 'widgets/mypage_profile_section.dart';
import 'widgets/mypage_skeletons.dart';
import 'widgets/mypage_top_bar.dart';

/// 마이페이지 메인 (Android `MyPageScreen.kt`에 대응).
/// 하위 화면에서 돌아올 때마다 다시 불러온다(Android `ON_START`).
class MyPagePage extends ConsumerStatefulWidget {
  const MyPagePage({super.key});

  @override
  ConsumerState<MyPagePage> createState() => _MyPagePageState();
}

class _MyPagePageState extends ConsumerState<MyPagePage> with SinglePushMixin {
  Future<void> _open(Widget page) async {
    await pushOnce<void>(page);
    if (mounted) ref.read(myPageProvider.notifier).loadMyPage();
  }

  void _showToast(String message) {
    showHapHapToast(HapHapToastVisuals(message: message, isAlarm: false));
  }

  /// 최근 7일 안에 승인된 합격카드가 있으면 가장 최근 카드, 없으면 보관함.
  void _onPassCardClick(List<int> recentPassCardIds) {
    if (recentPassCardIds.isNotEmpty) {
      _open(PassCardDetailPage(registrationId: recentPassCardIds.first));
    } else {
      _open(const PassCardStoragePage());
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(myPageProvider);
    final summary = state.summary;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MyPageTopBar(
              isLoading: state.isLoading,
              onBackClick: () => Navigator.of(context).maybePop(),
              // 알림 화면은 아직 없다(Android도 동작 없음).
              onAlarmClick: () {},
              onSettingClick: () => _open(const SettingPage()),
            ),
            Expanded(
              child: HapHapPullRefresh(
                onRefresh: ref.read(myPageProvider.notifier).loadMyPage,
                hasScrollable: !state.isError,
                child: state.isError
                    ? const HapHapErrorView()
                    : SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: 50),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (state.isLoading || summary == null) ...const [
                              MyPageProfileSkeleton(),
                              MyPageAnnouncementSkeleton(),
                              SizedBox(height: 12),
                              MyPagePassCertificationSkeleton(),
                            ] else ...[
                              MyPageProfileSection(
                                profileImageUrl: summary.profileImageUrl,
                                nickname: summary.nickname,
                                point: summary.point,
                                onProfileEditClick: () =>
                                    _open(const ProfilePage()),
                                // 포인트 화면은 아직 없다(Android도 동작 없음).
                                onPointClick: () {},
                              ),
                              if (summary.hasUpcomingAnnouncement) ...[
                                MyPageAnnouncementBanner(
                                  onBannerClick: () =>
                                      goToMainTab(context, AppNavTab.calendar),
                                ),
                                const SizedBox(height: 12),
                              ],
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                ),
                                child: IntrinsicHeight(
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Expanded(
                                        child: MyPagePassCertificationCard(
                                          type: PassCertificationType.rejected,
                                          count: summary
                                              .rejectedCertificationCount,
                                          onEnabledButtonClick: () => _open(
                                            const PassCertificationPage(),
                                          ),
                                          onDisabledButtonClick: () =>
                                              _showToast(
                                                PassCertificationType
                                                    .rejected
                                                    .disabledToastMessage,
                                              ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: MyPagePassCertificationCard(
                                          type: PassCertificationType.approved,
                                          count: summary
                                              .approvedCertificationCount,
                                          onEnabledButtonClick: () =>
                                              _onPassCardClick(
                                                summary.recentPassCardIds,
                                              ),
                                          onDisabledButtonClick: () =>
                                              _showToast(
                                                PassCertificationType
                                                    .approved
                                                    .disabledToastMessage,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 32),
                            if (state.isApplicationLoading) ...const [
                              MyPageApplicationSectionSkeleton(),
                              SizedBox(height: 22),
                            ] else if (state.applicationList.isNotEmpty) ...[
                              MyPageApplicationSection(
                                applicationList: state.applicationList,
                                onApplicationClick: (id) =>
                                    _open(JobDetailPage(postingId: id)),
                                onMoreClick: () =>
                                    _open(const MyApplicationPage()),
                              ),
                              const SizedBox(height: 22),
                            ],
                            if (state.isLoading) ...const [
                              MyPageMenuSkeletonItem(textWidth: 88),
                              SizedBox(height: 12),
                              MyPageMenuSkeletonItem(textWidth: 97),
                              SizedBox(height: 12),
                              MyPageMenuSkeletonItem(textWidth: 114),
                            ] else ...[
                              MyPageMenuItem(
                                text: '내가 찜한 공고',
                                onClick: () => _open(const ScrapListPage()),
                              ),
                              const SizedBox(height: 12),
                              MyPageMenuItem(
                                text: '합격카드 보관함',
                                onClick: () =>
                                    _open(const PassCardStoragePage()),
                              ),
                              const SizedBox(height: 12),
                              // 콘텐츠 화면은 아직 없다(Android도 동작 없음).
                              MyPageMenuItem(
                                text: '내가 작성한 콘텐츠',
                                onClick: () {},
                              ),
                            ],
                          ],
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
