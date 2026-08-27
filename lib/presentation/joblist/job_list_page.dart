import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/type/card_type.dart';
import '../../core/widgets/card/haphap_card.dart';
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
                onSearchBarClick: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SearchPage()),
                ),
              ),
            ),
            const SizedBox(height: 22),
            HapHapCategoryChipList(
              selectedCategories: state.selectedCategories,
              onFilterClick: notifier.updateSelectedChips,
            ),
            const SizedBox(height: 10),
            Expanded(
              child: state.jobList.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.only(top: 190),
                      child: JobListIconEmpty(text: '해당 카테고리에 등록된 공고가 없습니다'),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 2,
                      ),
                      itemCount: (state.jobList.length / 2).ceil(),
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, rowIndex) {
                        final leftIndex = rowIndex * 2;
                        final rightIndex = leftIndex + 1;
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _JobListCard(
                                job: state.jobList[leftIndex],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: rightIndex < state.jobList.length
                                  ? _JobListCard(job: state.jobList[rightIndex])
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _JobListCard extends StatelessWidget {
  const _JobListCard({required this.job});

  final JobListItemModel job;

  @override
  Widget build(BuildContext context) {
    return HapHapCard(
      type: CardType.small,
      imageUrl: job.imageUrl,
      text: job.category.label,
      stage: job.stage,
      dDay: job.dDay,
      company: job.company,
      description: job.title,
      onCardClick: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => JobDetailPage(postingId: job.id)),
      ),
    );
  }
}
