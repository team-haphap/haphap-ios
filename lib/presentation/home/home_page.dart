import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_colors.dart';
import '../../core/widgets/haphap_nav_bar.dart';
import '../../core/widgets/refresh/haphap_pull_refresh.dart';
import '../../core/widgets/searchbar/haphap_search_bar.dart';
import '../jobdetail/job_detail_page.dart';
import '../mypage/mypage_page.dart';
import '../navigation/navigation_riverpod.dart';
import '../search/search_page.dart';
import 'home_riverpod.dart';
import 'widgets/home_banner_section.dart';
import 'widgets/home_my_application_section.dart';
import 'widgets/home_job_filter_bottom_sheet.dart';
import 'widgets/home_popular_job_section.dart';
import 'widgets/home_recent_job_section.dart';
import 'widgets/home_top_bar.dart';
import 'widgets/home_skeleton.dart';
import '../../core/widgets/skeleton/haphap_skeleton_box.dart';

/// 홈 (Android `HomeScreen.kt`에 대응).
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    // Android `LifecycleEventEffect(ON_RESUME)`에 대응 — 최초 진입, 앱 복귀,
    // 홈 탭 재진입, 상세/검색 화면에서 돌아올 때 사용자 섹션을 갱신한다.
    _lifecycleListener = AppLifecycleListener(onResume: _refreshUserSections);
    Future.microtask(() {
      if (!mounted) return;
      ref.read(homeProvider.notifier).onHomeEntry();
      _refreshUserSections();
    });
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  void _refreshUserSections() {
    if (!mounted) return;
    final notifier = ref.read(homeProvider.notifier);
    notifier.refreshUserSections();
    notifier.refreshPopularPostings();
  }

  /// 화면설계서 3-6·4-4·5-4 — 카드를 여러 번 눌러도 처음 누른 공고만 연다.
  bool _navigating = false;

  Future<void> _push(Widget page) async {
    if (_navigating) return;
    _navigating = true;
    try {
      await Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
    } finally {
      _navigating = false;
    }
    _refreshUserSections();
  }

  void _navigateToJobDetail(int postingId) =>
      _push(JobDetailPage(postingId: postingId));

  Future<void> _openUrl(String? url) async {
    if (url == null) return;
    final uri = Uri.tryParse(url);
    final scheme = uri?.scheme.toLowerCase();
    if (uri == null || (scheme != 'http' && scheme != 'https')) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      // Android도 `runCatching`으로 실패를 무시한다.
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(homeProvider);
    final notifier = ref.read(homeProvider.notifier);

    final showSkeleton =
        state.initialBannerLoading ||
        state.initialUserSectionsLoading ||
        state.initialPopularLoading;
    ref.listen(navigationProvider, (previous, next) {
      if (previous != AppNavTab.home && next == AppNavTab.home) {
        _refreshUserSections();
      }
    });

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          HomeTopBar(
            isLoading: showSkeleton,
            point: 100, // TODO: 추후 마이페이지 개발 후 연결
            onPointClick: () {},
            onProfileClick: () => _push(const MyPagePage()),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: showSkeleton
                ? const HapHapSkeletonBox(height: 42, radius: 8)
                : HapHapSearchBar(
                    placeholder: '공고명을 검색해보세요!',
                    onSearchBarClick: () => _push(const SearchPage()),
                  ),
          ),
          Expanded(
            child: HapHapPullRefresh(
              onRefresh: notifier.refresh,
              child: showSkeleton
                  ? const HomeSkeleton()
                  : ListView(
                      padding: EdgeInsets.zero,
                      children: [
                        const SizedBox(height: 8),
                        HomeBannerSection(
                          bannerList: state.bannerList,
                          onBannerClick: _openUrl,
                        ),
                        if (state.myApplicationCardList.isNotEmpty) ...[
                          // 디자인: 배너 영역 아래 16(8+8) 뒤에 내 지원 영역.
                          const SizedBox(height: 16),
                          HomeMyApplicationSection(
                            myApplicationCardList: state.myApplicationCardList,
                            onListCardClick: _navigateToJobDetail,
                            onMoreClick: () {}, // TODO: 추후 마이페이지 개발 후 연결
                          ),
                        ],
                        if (state.recentJobCardList.isNotEmpty) ...[
                          HomeRecentJobSection(
                            recentJobCardList: state.recentJobCardList,
                            onRecentCardClick: _navigateToJobDetail,
                          ),
                          const SizedBox(height: 12),
                        ],
                        HomePopularJobSection(
                          isLoading: state.popularLoading,
                          hasError: state.popularError,
                          popularJobCardList: state.popularJobCardList,
                          selectedCategories: state.selectedCategories,
                          onFilterClick: notifier.updateSelectedChips,
                          onFilterIconClick: () async {
                            final picked = await showHomeJobFilterBottomSheet(
                              context,
                              initial: state.selectedCategories,
                            );
                            if (picked != null) {
                              notifier.applySelectedCategories(picked);
                            }
                          },
                          onPopularCardClick: _navigateToJobDetail,
                        ),
                        // TODO: 추후 핸드오프 예정, 커뮤니티 화면으로 연결
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          child: Image.asset(
                            'assets/images/home/img_home_banner.png',
                            width: double.infinity,
                            fit: BoxFit.fitWidth,
                          ),
                        ),
                        const SizedBox(height: 64),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
