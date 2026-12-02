import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/constants/app_colors.dart';
import '../../core/widgets/error/haphap_error_view.dart';
import '../../core/widgets/textfield/haphap_search_text_field.dart';
import '../../core/widgets/toast/haphap_toast_trigger.dart';
import '../../core/widgets/toast/haphap_toast_visuals.dart';
import '../jobdetail/job_detail_page.dart';
import 'search_notifier.dart';
import 'search_riverpod.dart';
import 'widgets/search_default_section.dart';
import 'widgets/search_result_section.dart';
import 'widgets/searching_section.dart';
import 'widgets/search_skeleton.dart';

// Android `0da3de0c` — 300ms -> 200ms.
const _searchDebounce = Duration(milliseconds: 200);

/// 검색 (Android `SearchScreen.kt`에 대응).
class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  Timer? _debounce;

  /// Android `distinctUntilChanged()`에 대응 — 커서 이동처럼 글자가 그대로인
  /// 변경은 무시한다.
  String _lastQueriedText = '';

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    _debounce?.cancel();
    final text = _controller.text;
    // 최신 입력은 디바운스 없이 바로 알린다 — 지운 직후 도착한 이전
    // 자동완성 응답이 화면에 다시 뜨지 않게 하고, 빈 값이면 즉시 비운다.
    ref.read(searchProvider.notifier).onRawInputChanged(text);
    if (text.trim().isEmpty) {
      if (text != _lastQueriedText) {
        _lastQueriedText = text;
        ref.read(searchProvider.notifier).onQueryChanged(text);
      }
      return;
    }
    _debounce = Timer(_searchDebounce, () {
      if (text == _lastQueriedText) return;
      _lastQueriedText = text;
      ref.read(searchProvider.notifier).onQueryChanged(text);
    });
  }

  /// 검색 실행(직접 입력·최근·인기·관련 공통). 앞뒤 공백을 뺀 검색어를
  /// 검색창에 넣고, 대기 중인 자동완성 요청은 취소한다.
  void _runSearch(String text, {required bool saveRecent}) {
    final keyword = text.trim();
    if (keyword.isEmpty) {
      // 화면설계서 1-5: 검색·저장·집계 없이 토스트만(3초).
      showHapHapToast(
        const HapHapToastVisuals(message: '검색어를 입력하세요', isAlarm: false),
      );
      return;
    }
    if (_controller.text != keyword) {
      _controller.value = TextEditingValue(
        text: keyword,
        selection: TextSelection.collapsed(offset: keyword.length),
      );
    }
    _debounce?.cancel();
    _lastQueriedText = keyword;
    FocusScope.of(context).unfocus();
    ref.read(searchProvider.notifier).search(keyword, saveRecent: saveRecent);
  }

  void _openJobDetail(int postingId) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => JobDetailPage(postingId: postingId)),
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchProvider);
    final notifier = ref.read(searchProvider.notifier);
    final showError = state.hasInitialError;
    ref.listen(searchProvider.select((state) => state.isInitialLoading), (
      previous,
      isLoading,
    ) {
      if (previous == true &&
          !isLoading &&
          !ref.read(searchProvider).hasInitialError) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _focusNode.requestFocus();
        });
      }
    });

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      behavior: HitTestBehavior.opaque,
                      child: SvgPicture.asset(
                        'assets/icons/common/icn_back_30.svg',
                        width: 30,
                        height: 30,
                      ),
                    ),
                    const SizedBox(width: 10),
                    if (!showError)
                      Expanded(
                        child: state.isInitialLoading
                            ? const SearchFieldSkeleton()
                            : HapHapSearchTextField(
                                controller: _controller,
                                focusNode: _focusNode,
                                // 화면설계서 1-1·1-2: 진입 시 플레이스홀더 없이 커서만,
                                // 지운 뒤에도 다시 보이지 않는다.
                                placeholder: '',
                                onSearch: () => _runSearch(
                                  _controller.text,
                                  saveRecent: true,
                                ),
                              ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: showError
                    ? const HapHapErrorView(center: true)
                    : state.isInitialLoading
                    ? const SearchSkeleton()
                    : switch (state.section) {
                        SearchSection.defaultSection => SearchDefaultSection(
                          recentSearchUiState: state.recentSearchListUiState,
                          recentSearchList: state.recentSearchList,
                          popularKeywordList: state.popularKeywordList,
                          showPopular: !state.hasInput,
                          // 최근 검색어를 다시 고르면 날짜 갱신·맨 위로(3-1).
                          onRecentItemClick: (k) =>
                              _runSearch(k, saveRecent: true),
                          onDeleteClick: notifier.deleteRecentSearchItem,
                          // 인기·관련 검색어는 최근 검색어에 저장하지 않는다(3-1).
                          onPopularItemClick: (k) =>
                              _runSearch(k, saveRecent: false),
                        ),
                        SearchSection.searching => SearchingSection(
                          searchAutoCompleteList: state.searchAutoCompleteList,
                          relatedKeywordList: state.relatedKeywordList,
                          onAutoCompleteItemClick: _openJobDetail,
                          onRelatedItemClick: (k) =>
                              _runSearch(k, saveRecent: false),
                        ),
                        SearchSection.result => SearchResultSection(
                          searchResultUiState: state.searchResultListUiState,
                          selectedCategories: state.selectedCategories,
                          onFilterClick: notifier.updateSelectedChips,
                          searchResultList: state.searchResultList,
                          onCardClick: _openJobDetail,
                          onLoadMoreSearchList: () =>
                              notifier.getSearchResultList(hasNextPage: true),
                        ),
                      },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
