import 'package:flutter/material.dart';

import '../../../core/extensions/scroll_controller_ext.dart';
import '../../../core/state/ui_state.dart';
import '../../../core/type/card_type.dart';
import '../../../core/widgets/card/haphap_card.dart';
import '../../../core/widgets/chip/haphap_category_chip_list.dart';
import '../../../data/model/search/search_result_item_model.dart';
import '../../../domain/entity/home/job_category.dart';
import 'search_icon_empty.dart';

/// Android `SearchResultSection.kt`에 대응.
class SearchResultSection extends StatefulWidget {
  const SearchResultSection({
    super.key,
    required this.searchResultUiState,
    required this.selectedCategories,
    required this.onFilterClick,
    required this.searchResultList,
    required this.onCardClick,
    required this.onLoadMoreSearchList,
  });

  final UiState<List<SearchResultItemModel>> searchResultUiState;
  final Set<JobCategory> selectedCategories;
  final ValueChanged<String> onFilterClick;
  final List<SearchResultItemModel> searchResultList;
  final ValueChanged<int> onCardClick;
  final VoidCallback onLoadMoreSearchList;

  @override
  State<SearchResultSection> createState() => _SearchResultSectionState();
}

class _SearchResultSectionState extends State<SearchResultSection> {
  final _scrollController = ScrollController();
  VoidCallback? _removeBottomReachedListener;

  @override
  void initState() {
    super.initState();
    _removeBottomReachedListener = _scrollController.onBottomReached(
      threshold: 300,
      isLoading: () => widget.searchResultUiState is UiStateLoading,
      onLoadMore: widget.onLoadMoreSearchList,
    );
  }

  @override
  void didUpdateWidget(covariant SearchResultSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedCategories != widget.selectedCategories &&
        _scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  @override
  void dispose() {
    _removeBottomReachedListener?.call();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final uiState = widget.searchResultUiState;
    final showGrid = uiState is UiStateSuccess || uiState is UiStateLoading;

    return Column(
      children: [
        HapHapCategoryChipList(
          selectedCategories: widget.selectedCategories,
          onFilterClick: widget.onFilterClick,
        ),
        const SizedBox(height: 10),
        Expanded(
          child: !showGrid
              ? const SizedBox.shrink()
              // Android는 Empty 상태(성공했는데 비었음)에서만 빈 화면을 띄운다.
              : uiState is UiStateSuccess && widget.searchResultList.isEmpty
              ? const Padding(
                  padding: EdgeInsets.only(top: 186),
                  child: SearchIconEmpty(text: '검색 결과가 없습니다'),
                )
              : ListView.separated(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 2,
                  ),
                  itemCount: (widget.searchResultList.length / 2).ceil(),
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, rowIndex) {
                    final leftIndex = rowIndex * 2;
                    final rightIndex = leftIndex + 1;
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _SearchResultCard(
                            job: widget.searchResultList[leftIndex],
                            onCardClick: widget.onCardClick,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: rightIndex < widget.searchResultList.length
                              ? _SearchResultCard(
                                  job: widget.searchResultList[rightIndex],
                                  onCardClick: widget.onCardClick,
                                )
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
}

class _SearchResultCard extends StatelessWidget {
  const _SearchResultCard({required this.job, required this.onCardClick});

  final SearchResultItemModel job;
  final ValueChanged<int> onCardClick;

  @override
  Widget build(BuildContext context) {
    return HapHapCard(
      type: CardType.small,
      imageUrl: job.imageUrl,
      category: job.category,
      stage: job.stage,
      dDay: job.dDay,
      company: job.companyName,
      description: job.title,
      onCardClick: () => onCardClick(job.id),
    );
  }
}
