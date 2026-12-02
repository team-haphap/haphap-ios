import 'package:flutter/material.dart';

import '../../../core/extensions/scroll_controller_ext.dart';
import '../../../core/state/ui_state.dart';
import '../../../data/model/joblist/job_list_item_model.dart';
import '../../../domain/entity/home/job_category.dart';
import '../../joblist/widgets/job_posting_grid.dart';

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

  final UiState<List<JobListItemModel>> searchResultUiState;
  final Set<JobCategory> selectedCategories;
  final ValueChanged<String> onFilterClick;
  final List<JobListItemModel> searchResultList;
  final ValueChanged<int> onCardClick;
  final VoidCallback onLoadMoreSearchList;

  @override
  State<SearchResultSection> createState() => _SearchResultSectionState();
}

class _SearchResultSectionState extends State<SearchResultSection> {
  // 새 검색·새 필터는 맨 위부터(이전 스크롤 위치를 되살리지 않음).
  final _scrollController = ScrollController(keepScrollOffset: false);

  /// 카드가 화면을 다 채우지 못해 스크롤이 안 될 때 다음 페이지를 한 번
  /// 부른 목록 길이(같은 길이에서 반복 호출하지 않게).
  int _autoLoadedAt = -1;

  void _loadMoreIfNotScrollable() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final count = widget.searchResultList.length;
      if (widget.searchResultUiState is! UiStateSuccess || count == 0) return;
      if (_autoLoadedAt == count) return;
      if (_scrollController.position.maxScrollExtent <= 0) {
        _autoLoadedAt = count;
        widget.onLoadMoreSearchList();
      }
    });
  }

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
    // 새 필터·새 검색(목록이 비워짐)이면 자동 다음 페이지 기준도 새로.
    if (oldWidget.selectedCategories != widget.selectedCategories ||
        widget.searchResultList.isEmpty) {
      _autoLoadedAt = -1;
    }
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
    _loadMoreIfNotScrollable();
    final uiState = widget.searchResultUiState;
    // 더 불러오는 중에는 이미 받은 목록을 그대로 보여준다.
    final showGrid = uiState is UiStateSuccess || uiState is UiStateLoading;
    final list = widget.searchResultList;
    return JobPostingGrid(
      selectedCategories: widget.selectedCategories,
      onFilterClick: widget.onFilterClick,
      // Android는 성공했는데 비었을 때만 빈 화면을 띄운다.
      items: !showGrid || (uiState is UiStateLoading && list.isEmpty)
          ? null
          : list,
      emptyText: '검색 결과가 없습니다',
      // 첫 페이지 실패(다음 페이지 실패는 보던 목록을 그대로 둔다).
      isError: uiState is UiStateFailure,
      onCardClick: widget.onCardClick,
      controller: _scrollController,
    );
  }
}
