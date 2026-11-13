import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_colors.dart';
import '../../core/widgets/haphap_nav_bar.dart';
import '../../core/widgets/searchbar/haphap_search_bar.dart';
import '../jobdetail/job_detail_page.dart';
import '../mypage/mypage_page.dart';
import '../navigation/navigation_riverpod.dart';
import '../search/search_page.dart';
import 'home_riverpod.dart';
import 'widgets/home_banner_section.dart';
import 'widgets/home_my_application_section.dart';
import 'widgets/home_popular_job_section.dart';
import 'widgets/home_recent_job_section.dart';
import 'widgets/home_top_bar.dart';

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
    Future.microtask(_refreshUserSections);
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  void _refreshUserSections() {
    if (!mounted) return;
    ref.read(homeProvider.notifier).refreshUserSections();
  }

  Future<void> _push(Widget page) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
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
      // Instagram 앱이 링크를 피드로 여는 경우에도 게시물 경로를 유지한다.
      final isInstagram =
          uri.host == 'instagram.com' || uri.host.endsWith('.instagram.com');
      await launchUrl(
        uri,
        mode: isInstagram
            ? LaunchMode.inAppBrowserView
            : LaunchMode.externalApplication,
      );
    } catch (_) {
      // Android도 `runCatching`으로 실패를 무시한다.
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(homeProvider);
    final notifier = ref.read(homeProvider.notifier);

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
            point: 100, // TODO: 추후 마이페이지 개발 후 연결
            onPointClick: () {},
            onProfileClick: () => _push(const SafeArea(child: MyPagePage())),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: HapHapSearchBar(
              placeholder: '공고명을 검색해보세요!',
              onSearchBarClick: () => _push(const SearchPage()),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                const SizedBox(height: 8),
                HomeBannerSection(
                  bannerList: state.bannerList,
                  onBannerClick: _openUrl,
                ),
                if (state.myApplicationCardList.isNotEmpty) ...[
                  const SizedBox(height: 8),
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
                  onRetry: notifier.retryPopularPostings,
                  popularJobCardList: state.popularJobCardList,
                  selectedCategories: state.selectedCategories,
                  onFilterClick: notifier.updateSelectedChips,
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
        ],
      ),
    );
  }
}
