import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/state/ui_state.dart';
import '../../core/widgets/searchbar/haphap_search_bar.dart';
import '../../core/widgets/refresh/haphap_pull_refresh.dart';
import '../jobdetail/job_detail_page.dart';
import '../home/widgets/home_job_filter_bottom_sheet.dart';
import '../search/search_page.dart';
import 'job_list_riverpod.dart';
import 'widgets/job_posting_grid.dart';
import '../../core/widgets/skeleton/haphap_content_skeletons.dart';
import '../../core/widgets/skeleton/haphap_skeleton_box.dart';

/// 리스트 (Android `JobListScreen.kt`에 대응).
class JobListPage extends ConsumerWidget {
  const JobListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(jobListProvider);
    final notifier = ref.read(jobListProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: state.isInitialLoading
                  ? const HapHapSkeletonBox(height: 42, radius: 8)
                  : HapHapSearchBar(
                      placeholder: '공고명을 검색해보세요!',
                      onSearchBarClick: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const SearchPage()),
                      ),
                    ),
            ),
            const SizedBox(height: 22),
            if (state.isInitialLoading)
              const Expanded(child: _JobListSkeleton())
            else
              Expanded(
                // Android처럼 로딩/실패 중에는 목록을 비워 두고, 성공했는데 비었을
                // 때만 안내를 보여준다. 칩을 바꾸면 목록이 새로 그려져 맨 위부터
                // 시작한다(Android `gridState.scrollToItem(0)`).
                child: HapHapPullRefresh(
                  onRefresh: notifier.refresh,
                  hasScrollable:
                      state.jobListUiState is UiStateSuccess &&
                      state.jobList.isNotEmpty,
                  child: JobPostingGrid(
                    selectedCategories: state.selectedCategories,
                    onFilterClick: notifier.updateSelectedChips,
                    onIconFilterClick: () async {
                      final picked = await showHomeJobFilterBottomSheet(
                        context,
                        initial: state.selectedCategories,
                      );
                      if (context.mounted && picked != null) {
                        notifier.applySelectedCategories(picked);
                      }
                    },
                    items: switch (state.jobListUiState) {
                      UiStateSuccess(:final data) => data,
                      _ => null,
                    },
                    emptyText: '해당 카테고리에 등록된 공고가 없습니다',
                    isError: state.jobListUiState is UiStateFailure,
                    onCardClick: (id) => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => JobDetailPage(postingId: id),
                      ),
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

class _JobListSkeleton extends StatelessWidget {
  const _JobListSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(top: 2),
      children: [
        const HapHapSkeletonChips(widths: [36, 41, 41, 41, 41, 41, 41, 41, 41]),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            spacing: 18,
            children: [
              for (var index = 0; index < 3; index++)
                const Row(
                  spacing: 10,
                  children: [
                    Expanded(child: HapHapPostingCardSkeleton()),
                    Expanded(child: HapHapPostingCardSkeleton()),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}
