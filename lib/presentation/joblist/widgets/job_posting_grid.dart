import 'package:flutter/material.dart';

import '../../../core/widgets/card/haphap_list_card.dart';
import '../../../core/widgets/chip/haphap_category_chip_list.dart';
import '../../../core/widgets/error/haphap_error_view.dart';
import '../../../data/model/joblist/job_list_item_model.dart';
import '../../../domain/entity/home/job_category.dart';
import 'job_list_icon_empty.dart';

/// 공고 리스트 탭과 검색 결과가 같이 쓰는 목록 부분 — 카테고리 칩 줄 +
/// 2열 공고 카드 + 결과 없음 안내. 두 화면은 위쪽(검색바 버튼 / 검색
/// 입력창)과 서버 API만 다르고 이 부분은 똑같이 보인다(화면설계서 '공고
/// 리스트' Case 1·2).
class JobPostingGrid extends StatelessWidget {
  const JobPostingGrid({
    super.key,
    required this.selectedCategories,
    required this.onFilterClick,
    required this.items,
    required this.emptyText,
    required this.onCardClick,
    this.controller,
    this.onIconFilterClick,
    this.isError = false,
  });

  /// 비어있으면 "전체" 선택.
  final Set<JobCategory> selectedCategories;
  final ValueChanged<String> onFilterClick;
  final VoidCallback? onIconFilterClick;

  /// null이면 목록 영역을 비워 둔다(불러오는 중·실패). 빈 목록이면 [emptyText].
  final List<JobListItemModel>? items;
  final String emptyText;
  final ValueChanged<int> onCardClick;

  /// 목록을 불러오지 못했으면 에러 처리 뷰(디자인 '에러처리뷰').
  final bool isError;

  /// 검색 결과의 '끝까지 스크롤하면 더 불러오기'용.
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final list = items;
    return Column(
      children: [
        HapHapCategoryChipList(
          selectedCategories: selectedCategories,
          onFilterClick: onFilterClick,
          onIconFilterClick: onIconFilterClick,
          filterBadgeCount: onIconFilterClick == null
              ? 0
              : selectedCategories.length,
        ),
        const SizedBox(height: 10),
        Expanded(
          child: isError
              // 칩은 그대로 두어 다시 누르면 재시도된다.
              ? const HapHapErrorView(topPadding: 130)
              : list == null
              ? const SizedBox.shrink()
              : list.isEmpty
              ? Padding(
                  // 디자인: 안내 아이콘이 칩 영역 아래 188, 좌우 20.
                  padding: const EdgeInsets.fromLTRB(20, 188, 20, 0),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: JobListIconEmpty(text: emptyText),
                  ),
                )
              : ListView.separated(
                  controller: controller,
                  // 디자인: 칩 아래 12(10 + 2)에서 시작, 끝에 빈 공간 64.
                  padding: const EdgeInsets.fromLTRB(20, 2, 20, 64),
                  itemCount: (list.length / 2).ceil(),
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, rowIndex) {
                    final left = rowIndex * 2;
                    final right = left + 1;
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _card(list[left])),
                        const SizedBox(width: 10),
                        Expanded(
                          child: right < list.length
                              ? _card(list[right])
                              : const SizedBox.shrink(),
                        ),
                      ],
                    );
                  },
                ),
        ),
      ],
    );
  }

  // 화면이 넘어가는 동안 Flutter가 추가 탭을 막아 상세는 한 번만 열린다.
  Widget _card(JobListItemModel job) => HapHapListCard(
    imageUrl: job.imageUrl,
    category: job.category,
    stage: job.stage,
    dDay: job.dDay,
    company: job.company,
    title: job.title,
    onCardClick: () => onCardClick(job.id),
  );
}
