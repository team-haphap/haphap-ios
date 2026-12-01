import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/state/ui_state.dart';
import '../../core/widgets/card/haphap_list_card.dart';
import '../../core/widgets/chip/haphap_category_chip_list.dart';
import '../../core/widgets/searchbar/haphap_search_bar.dart';
import '../../data/model/joblist/job_list_item_model.dart';
import '../jobdetail/job_detail_page.dart';
import '../search/search_page.dart';
import 'job_list_riverpod.dart';
import 'widgets/job_list_icon_empty.dart';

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
              child: HapHapSearchBar(
                placeholder: '공고명을 검색해보세요!',
                onSearchBarClick: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const SearchPage())),
              ),
            ),
            const SizedBox(height: 22),
            HapHapCategoryChipList(
              selectedCategories: state.selectedCategories,
              onFilterClick: notifier.updateSelectedChips,
            ),
            const SizedBox(height: 10),
            Expanded(
              // Android처럼 로딩/실패 중에는 아무것도 그리지 않고, 성공했는데 비었을
              // 때만 빈 화면을 보여준다. 칩을 바꾸면 목록이 새로 그려져 맨 위부터
              // 시작한다(Android `gridState.scrollToItem(0)`).
              child: switch (state.jobListUiState) {
                UiStateSuccess(:final data) when data.isEmpty => const Padding(
                  // 디자인: 아이콘이 검색바 영역(62)+칩 영역 아래 188.
                  padding: EdgeInsets.fromLTRB(20, 188, 20, 0),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: JobListIconEmpty(text: '해당 카테고리에 등록된 공고가 없습니다'),
                  ),
                ),
                UiStateSuccess(:final data) => _JobListGrid(jobList: data),
                _ => const SizedBox.shrink(),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _JobListGrid extends StatelessWidget {
  const _JobListGrid({required this.jobList});

  final List<JobListItemModel> jobList;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      // 디자인: 칩 아래 12(칩 목록 아래 10 + 2)에서 시작, 끝에 빈 공간 64.
      padding: const EdgeInsets.fromLTRB(20, 2, 20, 64),
      itemCount: (jobList.length / 2).ceil(),
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, rowIndex) {
        final leftIndex = rowIndex * 2;
        final rightIndex = leftIndex + 1;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _JobListCard(job: jobList[leftIndex])),
            const SizedBox(width: 10),
            Expanded(
              child: rightIndex < jobList.length
                  ? _JobListCard(job: jobList[rightIndex])
                  : const SizedBox.shrink(),
            ),
          ],
        );
      },
    );
  }
}

class _JobListCard extends StatelessWidget {
  const _JobListCard({required this.job});

  final JobListItemModel job;

  @override
  Widget build(BuildContext context) {
    return HapHapListCard(
      imageUrl: job.imageUrl,
      category: job.category,
      stage: job.stage,
      dDay: job.dDay,
      company: job.company,
      title: job.title,
      // 화면이 넘어가는 동안 Flutter가 추가 탭을 막아 상세는 한 번만 열린다
      // (테스트 '카드를 연타해도 상세 화면은 한 번만 열린다').
      onCardClick: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => JobDetailPage(postingId: job.id)),
      ),
    );
  }
}
