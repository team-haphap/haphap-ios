import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/constants/app_colors.dart';
import '../../core/widgets/textfield/haphap_search_text_field.dart';
import '../../core/widgets/toast/haphap_toast_trigger.dart';
import '../../core/widgets/toast/haphap_toast_visuals.dart';
import '../jobdetail/job_detail_page.dart';
import 'search_notifier.dart';
import 'search_riverpod.dart';
import 'widgets/search_default_section.dart';
import 'widgets/search_result_section.dart';
import 'widgets/searching_section.dart';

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
    // Android `115125de` — 검색 화면에 들어오면 바로 입력할 수 있게 포커스를 준다.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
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

  Future<void> _onSearch() async {
    final accepted = await ref
        .read(searchProvider.notifier)
        .onSearchSubmit(_controller.text);
    if (!accepted) {
      showHapHapToast(
        const HapHapToastVisuals(message: '검색어를 입력해주세요', isAlarm: false),
      );
    }
  }

  void _openJobDetail(int postingId) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => JobDetailPage(postingId: postingId)),
    );
  }

  void _selectKeyword(String keyword) {
    _controller.text = keyword;
    FocusScope.of(context).unfocus();
    ref.read(searchProvider.notifier).onKeywordSelected(keyword);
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
                    Expanded(
                      child: HapHapSearchTextField(
                        controller: _controller,
                        focusNode: _focusNode,
                        placeholder: '공고명을 검색해보세요!',
                        onSearch: _onSearch,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: switch (state.section) {
                  SearchSection.defaultSection => SearchDefaultSection(
                    recentSearchUiState: state.recentSearchListUiState,
                    popularSearchUiState: state.trendJobListUiState,
                    recentSearchList: state.recentSearchList,
                    trendJobList: state.trendJobList,
                    onRecentItemClick: _selectKeyword,
                    onDeleteClick: notifier.deleteRecentSearchItem,
                    onCardClick: _openJobDetail,
                  ),
                  SearchSection.searching => SearchingSection(
                    searchAutoCompleteList: state.searchAutoCompleteList,
                    relatedKeywordList: state.relatedKeywordList,
                    onAutoCompleteItemClick: _openJobDetail,
                    onRelatedItemClick: _selectKeyword,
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
