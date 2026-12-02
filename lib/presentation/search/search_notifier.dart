import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/ui_state.dart';
import '../../core/util/result.dart';
import '../../data/model/search/recent_search_item_model.dart';
import '../../data/model/search/related_keyword_item_model.dart';
import '../../data/model/search/search_auto_complete_item_model.dart';
import '../../data/model/search/popular_keyword_item_model.dart';
import '../../data/model/joblist/job_list_item_model.dart';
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
    this.popularKeywordList = const [],
    this.popularKeywordUiState = const UiStateIdle(),
    this.hasInput = false,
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
  final List<JobListItemModel> searchResultList;
  final List<RecentSearchItemModel> recentSearchList;
  final List<PopularKeywordItemModel> popularKeywordList;
  final UiState<List<PopularKeywordItemModel>> popularKeywordUiState;

  /// 검색창에 글자(공백 제외)가 있는지. 입력 중에는 인기 검색어를 숨긴다
  /// (디자인 '검색어 입력시 인기 차트 XX', 'db에 없는 단어 검색 시').
  final bool hasInput;
  final UiState<List<RecentSearchItemModel>> recentSearchListUiState;
  final UiState<List<JobListItemModel>> searchResultListUiState;

  final int searchResultPage;
  final bool hasNextSearchResult;
  final String? storedSearchText;

  bool get isInitialLoading =>
      recentSearchListUiState is UiStateIdle ||
      popularKeywordUiState is UiStateIdle ||
      popularKeywordUiState is UiStateLoading;

  /// 보여줄 것이 하나도 없을 때(최근·인기 모두 실패)만 에러 화면.
  /// 하나라도 있으면 그 영역만 비우고 검색은 계속 쓸 수 있게 한다.
  bool get hasInitialError =>
      recentSearchListUiState is UiStateFailure &&
      popularKeywordUiState is UiStateFailure;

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
    List<JobListItemModel>? searchResultList,
    List<RecentSearchItemModel>? recentSearchList,
    List<PopularKeywordItemModel>? popularKeywordList,
    UiState<List<PopularKeywordItemModel>>? popularKeywordUiState,
    bool? hasInput,
    UiState<List<RecentSearchItemModel>>? recentSearchListUiState,
    UiState<List<JobListItemModel>>? searchResultListUiState,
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
      popularKeywordList: popularKeywordList ?? this.popularKeywordList,
      popularKeywordUiState:
          popularKeywordUiState ?? this.popularKeywordUiState,
      hasInput: hasInput ?? this.hasInput,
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
  bool _disposed = false;

  @override
  SearchState build() {
    ref.onDispose(() => _disposed = true);
    Future.microtask(() {
      getRecentSearchList();
      getPopularKeywordList();
    });
    return const SearchState();
  }

  /// Android `observeSearchInput`(디바운스)에 대응 — 페이지에서 디바운스한 뒤 호출한다.
  /// 입력이 바뀌는 즉시(디바운스 전) 호출된다. 이 값과 다른 검색어의
  /// 자동완성 응답은 [getSearchingList]에서 버린다.
  void onRawInputChanged(String text) {
    _latestQuery = text;
    final hasInput = text.trim().isNotEmpty;
    if (hasInput != state.hasInput) state = state.copyWith(hasInput: hasInput);
    // 검색한 단어를 지우거나 고치면, 아직 오는 중인 그 검색의 결과(다음
    // 페이지 포함)는 버리고 결과 화면도 바로 닫는다 — 지운 뒤 이전 결과가
    // 되살아나거나, 다시 원래 단어로 돌아왔을 때 로딩이 멈춰 있지 않게.
    if (text != state.storedSearchText) {
      _invalidateResults();
      if (state.searchResultListUiState is! UiStateIdle) {
        state = state.copyWith(searchResultListUiState: const UiStateIdle());
      }
    }
  }

  void onQueryChanged(String text) {
    _latestQuery = text;
    if (text != state.storedSearchText) _invalidateResults();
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

  /// 가장 최근에 입력된 검색어. 늦게 도착한 이전 자동완성 응답을 버리는 데 쓴다.
  String _latestQuery = '';

  /// 자동완성 요청 번호 — 'A → B → A'처럼 같은 글자로 돌아와도 마지막
  /// 요청의 응답만 반영한다.
  int _autocompleteRequest = 0;

  Future<void> getSearchingList(String? q) async {
    final request = ++_autocompleteRequest;
    final result = await ref.read(searchRepositoryProvider).getSearchingList(q);
    if (_disposed) return;
    // Android `0a909bba` — 검색어를 지운 뒤 이전 요청의 응답이 늦게 와서
    // 자동완성 목록이 다시 채워지지 않도록, 지금 검색어의 마지막 응답만 반영한다.
    if (q != _latestQuery || request != _autocompleteRequest) return;
    switch (result) {
      case Ok(:final value):
        state = state.copyWith(
          searchAutoCompleteList: value.relatedPostings,
          relatedKeywordList: value.relatedKeywords,
        );
      case Err(:final error):
        // 화면설계서: 실패 시 빈 화면 — 이전 검색어의 바로가기가 남지 않게 비운다.
        debugPrint('자동 완성 호출에 실패했습니다: $error');
        state = state.copyWith(
          searchAutoCompleteList: const [],
          relatedKeywordList: const [],
        );
    }
  }

  /// 검색창의 검색(엔터/아이콘) 액션. 검색어가 비어있으면 false를 반환한다
  /// (호출부에서 "검색어를 입력하세요" 토스트(화면설계서)를 띄우는 데 쓴다).
  /// 최근 검색어로 저장한다.
  Future<bool> onSearchSubmit(String text) => search(text, saveRecent: true);

  /// 검색 실행 — 직접 입력·최근·인기·관련 검색어 공통.
  ///
  /// 화면설계서 기준:
  /// - 앞뒤 공백을 뺀 값으로 검색·저장·집계한다(2-1).
  /// - 공백뿐이면 검색·저장·집계하지 않고 false(1-5).
  /// - 최근 검색어 저장은 직접 입력·최근 검색어 선택만(3-1). 인기·관련은 저장 안 함.
  /// - 같은 검색어 요청이 진행 중이면 처음 것만 실행(1-3).
  /// - 집계는 첫 페이지가 정상 응답한 뒤 1회(0건 포함, 네트워크 실패 제외).
  Future<bool> search(String text, {required bool saveRecent}) async {
    final keyword = text.trim();
    if (keyword.isEmpty) return false;
    // 같은 검색어가 아직 진행 중이면(연타) 다시 보내지 않는다.
    if (keyword == _executingKeyword && keyword == state.storedSearchText) {
      return true;
    }
    final token = ++_searchToken;
    _executingKeyword = keyword;
    _uncountedKeywords.add(keyword);
    _autocompleteRequest++; // 검색 직전에 출발한 자동완성 응답은 버린다.

    _latestQuery = keyword;
    // 결과 요청을 먼저 시작한다 — 최근 검색어 저장이 늦게 끝나도 마지막에
    // 제출한 검색어의 결과가 보이게.
    state = state.copyWith(storedSearchText: keyword, hasInput: true);
    getSearchResultList().whenComplete(() {
      if (_searchToken == token) _executingKeyword = null;
    });

    if (saveRecent) {
      await ref.read(searchRepositoryProvider).saveRecentSearchItem(keyword);
      if (_disposed) return true;
      getRecentSearchList();
    }
    return true;
  }

  /// 아직 집계하지 않은 검색어 — 첫 검색이 실패한 뒤 칩을 눌러 다시
  /// 불러와 성공해도 그 검색을 1번 센다.
  /// 'A → B'처럼 빠르게 바꿔도 각각 센다.
  final _uncountedKeywords = <String>{};

  /// 진행 중인 검색어(중복 요청 방지)와 그 검색의 번호.
  String? _executingKeyword;
  int _searchToken = 0;

  Future<void> getRecentSearchList() async {
    final result = await ref
        .read(searchRepositoryProvider)
        .getRecentSearchItem();
    if (_disposed) return;
    switch (result) {
      case Ok(:final value):
        state = state.copyWith(
          recentSearchList: value,
          recentSearchListUiState: UiStateSuccess(value),
        );
      case Err(:final error):
        if (state.recentSearchListUiState is UiStateSuccess) return;
        state = state.copyWith(
          recentSearchListUiState: UiStateFailure(error.toString()),
        );
    }
  }

  Future<void> deleteRecentSearchItem(int id) async {
    await ref.read(searchRepositoryProvider).deleteRecentSearchItem(id);
    if (_disposed) return;
    getRecentSearchList();
  }

  Future<void> getPopularKeywordList() async {
    state = state.copyWith(popularKeywordUiState: const UiStateLoading());
    final result = await ref
        .read(searchRepositoryProvider)
        .getPopularKeywordList();
    if (_disposed) return;
    switch (result) {
      case Ok(:final value):
        state = state.copyWith(
          popularKeywordList: value,
          popularKeywordUiState: UiStateSuccess(value),
        );
      case Err(:final error):
        debugPrint('인기 검색어 불러오기 실패: $error');
        state = state.copyWith(
          popularKeywordUiState: state.popularKeywordList.isEmpty
              ? UiStateFailure(error.toString())
              : UiStateSuccess(state.popularKeywordList),
        );
    }
  }

  void updateSelectedChips(String label) {
    final next = toggleJobCategorySelection(state.selectedCategories, label);
    // 이미 선택된 상태를 다시 누르면 그대로 둔다(공고 리스트와 같음).
    // 단, 불러오기에 실패한 상태라면 다시 시도한다.
    if (setEquals(next, state.selectedCategories) &&
        state.searchResultListUiState is! UiStateFailure) {
      return;
    }
    state = state.copyWith(selectedCategories: next);
    getSearchResultList();
  }

  /// 가장 최근 검색 결과 요청 번호 — 칩·검색어를 바꾼 뒤 늦게 온 이전 응답
  /// (이전 조건의 다음 페이지 포함)이 새 결과에 섞이지 않게 한다.
  int _resultRequest = 0;

  /// 다음 페이지를 불러오는 중인지 — 스크롤을 빠르게 내려도 같은 페이지를
  /// 한 번만 부른다.
  bool _loadingMore = false;

  void _invalidateResults() {
    _resultRequest++;
    _loadingMore = false;
  }

  Future<void> getSearchResultList({bool hasNextPage = false}) async {
    final q = state.storedSearchText;
    // 서버는 빈 검색어를 거절한다(400 KEYWORD_REQUIRED).
    if (q == null || q.trim().isEmpty) return;
    if (hasNextPage) {
      if (!state.hasNextSearchResult || _loadingMore) return;
      // 첫 페이지가 아직 안 왔으면 더 불러오지 않는다.
      if (state.searchResultListUiState is! UiStateSuccess) return;
    }
    final request = ++_resultRequest;
    _loadingMore = hasNextPage;

    final requestPage = hasNextPage ? state.searchResultPage + 1 : 0;
    state = hasNextPage
        ? state.copyWith(searchResultListUiState: const UiStateLoading())
        // 새 검색·새 필터: 이전 결과 카드를 지우고 처음부터(이전 카드가
        // 눌리지 않게, 스크롤도 맨 위부터).
        : state.copyWith(
            searchResultList: const [],
            searchResultListUiState: const UiStateLoading(),
            searchResultPage: 0,
            hasNextSearchResult: true,
          );

    final category = state.selectedCategories.isEmpty
        ? null
        : state.selectedCategories.map((c) => c.label).toList();
    final repo = ref.read(searchRepositoryProvider);
    final result = await repo.getSearchResultList(
      q: q,
      category: category,
      page: requestPage,
      size: _defaultPageSize,
    );
    // 집계는 서버가 검색을 정상 처리했으면 1회 — 그 사이 칩을 바꾸거나
    // 화면을 닫아 결과를 안 보여주게 돼도 센다(0건 포함, 실패 제외).
    if (!hasNextPage && result is Ok && _uncountedKeywords.remove(q)) {
      repo.postSearchExecution(q);
    }
    if (_disposed || request != _resultRequest) return;
    _loadingMore = false;

    switch (result) {
      case Ok(:final value):
        // 페이지가 겹쳐 같은 공고가 다시 와도 한 번만 보인다.
        final seen = <int>{};
        final resultList = closedPostingsLast([
          for (final item in [
            if (hasNextPage) ...state.searchResultList,
            ...value.results,
          ])
            if (seen.add(item.id)) item,
        ]);
        state = state.copyWith(
          searchResultList: resultList,
          searchResultListUiState: UiStateSuccess(resultList),
          searchResultPage: value.page,
          hasNextSearchResult: value.hasNext,
        );
      case Err(:final error):
        if (hasNextPage) {
          // 다음 페이지만 실패 — 이미 보던 카드는 그대로 두고, 다시 스크롤하면
          // 같은 페이지를 다시 부른다.
          debugPrint('검색 결과 다음 페이지 실패: $error');
          state = state.copyWith(
            searchResultListUiState: UiStateSuccess(state.searchResultList),
          );
        } else {
          state = state.copyWith(
            searchResultListUiState: UiStateFailure(error.toString()),
          );
        }
    }
  }
}
