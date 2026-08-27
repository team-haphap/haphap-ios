import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/constants/app_colors.dart';
import '../../core/widgets/button/haphap_refresh_button.dart';
import '../../core/widgets/chip/haphap_category_chip_list.dart';
import '../../core/widgets/haphap_nav_bar.dart';
import '../../core/widgets/searchbar/haphap_search_bar.dart';
import '../../domain/entity/home/job_category.dart';
import '../navigation/navigation_riverpod.dart';
import '../search/search_page.dart';
import 'home_riverpod.dart';
import 'widgets/home_banner_section.dart';
import 'widgets/home_card_title.dart';
import 'widgets/home_count_card_section.dart';
import 'widgets/home_list_card_section.dart';
import 'widgets/home_recent_card_section.dart';

/// 홈 (Figma node 2947:14179, Android `HomeScreen.kt`에 대응).
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeProvider);

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  child: SvgPicture.asset(
                    'assets/icons/home/logo_wordmark.svg',
                    height: 20,
                    alignment: Alignment.centerLeft,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  child: HapHapSearchBar(
                    placeholder: '공고명을 검색해보세요!',
                    onSearchBarClick: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SearchPage()),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.only(bottom: 12),
                    children: [
                      const SizedBox(height: 8),
                      HomeBannerSection(banners: state.banners),
                      const SizedBox(height: 16),
                      if (state.summary != null)
                        HomeCountCardSection(summary: state.summary!),
                      const SizedBox(height: 24),
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: AppColors.gray100,
                      ),
                      const SizedBox(height: 24),
                      HomeCardTitle(
                        title: '최근 결과가 올라온 공고',
                        description: '지원자 결과가 활발하게 공유되고 있는 공고를 확인해요',
                        isMore: true,
                        onMoreClick: () => ref
                            .read(navigationProvider.notifier)
                            .setTab(AppNavTab.list),
                      ),
                      const SizedBox(height: 12),
                      HapHapCategoryChipList(
                        selectedCategories: state.selectedCategories,
                        onFilterClick: (label) => ref
                            .read(homeProvider.notifier)
                            .setSelectedCategories(
                              toggleJobCategorySelection(
                                state.selectedCategories,
                                label,
                              ),
                            ),
                      ),
                      const SizedBox(height: 12),
                      HomeRecentCardSection(
                        recentResultJobs: state.recentResultJobs,
                        onCardClick: (job) {
                          // TODO: 공고 상세 화면 이동 (Android NavigateToJobDetail에 대응).
                        },
                      ),
                      const SizedBox(height: 36),
                      const HomeCardTitle(
                        title: '오늘 발표 예상 공고',
                        description: '과거 패턴을 바탕으로 오늘 발표 가능성이 높은 공고를 확인해요',
                        isMore: false,
                      ),
                      const SizedBox(height: 12),
                      HomeListCardSection(
                        todayExpectedJobs: state.todayExpectedJobs,
                        onCardClick: (job) {
                          // TODO: 공고 상세 화면 이동 (Android NavigateToJobDetail에 대응).
                        },
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ],
            ),
            Positioned(
              right: 20,
              bottom: 10,
              child: HapHapRefreshButton(
                onButtonClick: () => ref.read(homeProvider.notifier).refresh(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
