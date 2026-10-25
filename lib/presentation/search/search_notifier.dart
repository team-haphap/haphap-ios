import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/ui_state.dart';
import '../../core/util/result.dart';
import '../../data/model/search/recent_search_item_model.dart';
import '../../data/model/search/related_keyword_item_model.dart';
import '../../data/model/search/search_auto_complete_item_model.dart';
import '../../data/model/search/search_popular_item_model.dart';
import '../../data/model/search/search_result_item_model.dart';
import '../../domain/entity/home/job_category.dart';
import 'search_riverpod.dart';

const _defaultPageSize = 20;

/// Android `SearchContract.SearchSection`에 대응.
enum SearchSection { defaultSection, searching, result }

/// Android `SearchContract.State`에 대응.
class SearchState {
  const SearchState({
    this.searchAutoCompleteList = const [],
    this.relatedKeywordList = const [],
    this.selectedCategories = const {},
    this.searchResultList = const [],
    this.recentSearchList = const [],
    this.trendJobList = const [],
    this.trendJobListUiState = const UiStateIdle(),
    this.recentSearchListUiState = const UiStateIdle(),
    this.searchResultListUiState = const UiStateIdle(),
    this.searchResultPage = 0,
    this.hasNextSearchResult = true,
    this.storedSearchText,
  });

  final List<SearchAutoCompleteItemModel> searchAutoCompleteList;
  final List<RelatedKeywordItemModel> relatedKeywordList;

  /// 비어있으면 "전체" 선택을 의미한다.
  final Set<JobCategory> selectedCategories;
  final List<SearchResultItemModel> searchResultList;
  final List<RecentSearchItemModel> recentSearchList;
  final List<SearchPopularItemModel> trendJobList;
  final UiState<List<SearchPopularItemModel>> trendJobListUiState;
  final UiState<List<RecentSearchItemModel>> recentSearchListUiState;
  final UiState<List<SearchResultItemModel>> searchResultListUiState;

  final int searchResultPage;
  final bool hasNextSearchResult;
  final String? storedSearchText;

  SearchSection get section {
    if (searchResultListUiState is! UiStateIdle) return SearchSection.result;
    if (searchAutoCompleteList.isNotEmpty || relatedKeywordList.isNotEmpty) {
      return SearchSection.searching;
    }
    return SearchSection.defaultSection;
  }

  SearchState copyWith({
    List<SearchAutoCompleteItemModel>? searchAutoCompleteList,
    List<RelatedKeywordItemModel>? relatedKeywordList,
    Set<JobCategory>? selectedCategories,
    List<SearchResultItemModel>? searchResultList,
    List<RecentSearchItemModel>? recentSearchList,
    List<SearchPopularItemModel>? trendJobList,
    UiState<List<SearchPopularItemModel>>? trendJobListUiState,
    UiState<List<RecentSearchItemModel>>? recentSearchListUiState,
    UiState<List<SearchResultItemModel>>? searchResultListUiState,
    int? searchResultPage,
    bool? hasNextSearchResult,
    String? storedSearchText,
    bool clearStoredSearchText = false,
  }) {
    return SearchState(
      searchAutoCompleteList:
          searchAutoCompleteList ?? this.searchAutoCompleteList,
      relatedKeywordList: relatedKeywordList ?? this.relatedKeywordList,
      selectedCategories: selectedCategories ?? this.selectedCategories,
      searchResultList: searchResultList ?? this.searchResultList,
      recentSearchList: recentSearchList ?? this.recentSearchList,
      trendJobList: trendJobList ?? this.trendJobList,
      trendJobListUiState: trendJobListUiState ?? this.trendJobListUiState,
      recentSearchListUiState:
          recentSearchListUiState ?? this.recentSearchListUiState,
      searchResultListUiState:
          searchResultListUiState ?? this.searchResultListUiState,
      searchResultPage: searchResultPage ?? this.searchResultPage,
      hasNextSearchResult: hasNextSearchResult ?? this.hasNextSearchResult,
      storedSearchText: clearStoredSearchText
          ? null
          : (storedSearchText ?? this.storedSearchText),
    );
  }
}

/// Android `SearchViewModel.kt`에 대응.
class SearchNotifier extends AutoDisposeNotifier<SearchState> {
  @override
  SearchState build() {
    Future.microtask(() {
      getRecentSearchList();
      getPopularList();
    });
    return const SearchState();
  }

  /// Android `observeSearchInput`(디바운스)에 대응 — 페이지에서 디바운스한 뒤 호출한다.
  void onQueryChanged(String text) {
    if (text.trim().isEmpty) {
      state = state.copyWith(
        searchAutoCompleteList: const [],
        relatedKeywordList: const [],
        searchResultListUiState: const UiStateIdle(),
        clearStoredSearchText: true,
      );
      return;
    }

    if (text != state.storedSearchText) {
      state = state.copyWith(searchResultListUiState: const UiStateIdle());
      getSearchingList(text);
    }
  }

  Future<void> getSearchingList(String? q) async {
    final result = await ref.read(searchRepositoryProvider).getSearchingList(q);
    switch (result) {
      case Ok(:final value):
        state = state.copyWith(
          searchAutoCompleteList: value.relatedPostings,
          relatedKeywordList: value.relatedKeywords,
        );
      case Err(:final error):
        // Android는 실패해도 직전 목록을 그대로 둔다(UiState만 Failure).
        debugPrint('자동 완성 호출에 실패했습니다: $error');
    }
  }

  /// 검색창의 검색(엔터/아이콘) 액션. 검색어가 비어있으면 false를 반환한다
  /// (호출부에서 "검색어를 입력해주세요" 토스트를 띄우는 데 쓴다).
  Future<bool> onSearchSubmit(String text) async {
    if (text.trim().isEmpty) return false;

    await ref.read(searchRepositoryProvider).saveRecentSearchItem(text);
    getRecentSearchList();

    state = state.copyWith(
      searchResultListUiState: const UiStateLoading(),
      storedSearchText: text,
    );
    getSearchResultList();
    return true;
  }

  /// 최근 검색어/관련 검색어 클릭 시 대응.
  Future<void> onKeywordSelected(String keyword) async {
    state = state.copyWith(storedSearchText: keyword);
    getSearchResultList();
  }

  Future<void> getRecentSearchList() async {
    final result = await ref
        .read(searchRepositoryProvider)
        .getRecentSearchItem();
    switch (result) {
      case Ok(:final value):
        state = state.copyWith(
          recentSearchList: value,
          recentSearchListUiState: UiStateSuccess(value),
        );
      case Err(:final error):
        state = state.copyWith(
          recentSearchListUiState: UiStateFailure(error.toString()),
        );
    }
  }

  Future<void> deleteRecentSearchItem(int id) async {
    await ref.read(searchRepositoryProvider).deleteRecentSearchItem(id);
    getRecentSearchList();
  }

  Future<void> getPopularList() async {
    state = state.copyWith(trendJobListUiState: const UiStateLoading());
    final result = await ref.read(searchRepositoryProvider).getPopularList();
    switch (result) {
      case Ok(:final value):
        state = state.copyWith(
          trendJobList: value,
          trendJobListUiState: UiStateSuccess(value),
        );
      case Err(:final error):
        state = state.copyWith(
          trendJobListUiState: UiStateFailure(error.toString()),
        );
    }
  }

  void updateSelectedChips(String label) {
    state = state.copyWith(
      selectedCategories: toggleJobCategorySelection(
        state.selectedCategories,
        label,
      ),
    );
    getSearchResultList();
  }

  Future<void> getSearchResultList({bool hasNextPage = false}) async {
    if (hasNextPage && !state.hasNextSearchResult) return;

    final requestPage = hasNextPage ? state.searchResultPage + 1 : 0;
    state = state.copyWith(searchResultListUiState: const UiStateLoading());

    final category = state.selectedCategories.isEmpty
        ? null
        : state.selectedCategories.map((c) => c.label).toList();
    final result = await ref
        .read(searchRepositoryProvider)
        .getSearchResultList(
          q: state.storedSearchText,
          category: category,
          page: requestPage,
          size: _defaultPageSize,
        );

    switch (result) {
      case Ok(:final value):
        final resultList = hasNextPage
            ? [...state.searchResultList, ...value.results]
            : value.results;
        state = state.copyWith(
          searchResultList: resultList,
          searchResultListUiState: UiStateSuccess(resultList),
          searchResultPage: value.page,
          hasNextSearchResult: value.hasNext,
        );
      case Err(:final error):
        state = state.copyWith(
          searchResultListUiState: UiStateFailure(error.toString()),
        );
    }
  }
}
