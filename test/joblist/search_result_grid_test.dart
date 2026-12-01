import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haphap_ios/core/state/ui_state.dart';
import 'package:haphap_ios/core/util/result.dart';
import 'package:haphap_ios/core/widgets/card/haphap_card.dart';
import 'package:haphap_ios/core/widgets/card/haphap_list_card.dart';
import 'package:haphap_ios/data/mapper/search/search_mapper.dart';
import 'package:haphap_ios/data/model/joblist/job_list_item_model.dart';
import 'package:haphap_ios/data/model/search/recent_search_item_model.dart';
import 'package:haphap_ios/data/model/search/popular_keyword_item_model.dart';
import 'package:haphap_ios/data/model/search/search_result_item_model.dart';
import 'package:haphap_ios/data/model/search/searching_model.dart';
import 'package:haphap_ios/data/remote/dto/search/search_result_list_response_dto.dart';
import 'package:haphap_ios/data/repository/api/search/search_repository.dart';
import 'package:haphap_ios/presentation/search/search_notifier.dart';
import 'package:haphap_ios/presentation/search/search_riverpod.dart';
import 'package:haphap_ios/presentation/search/widgets/search_result_section.dart';

JobListItemModel _item(int id, {String dDay = 'D-1'}) => JobListItemModel(
  id: id,
  imageUrl: '',
  company: '회사$id',
  title: '공고$id',
  category: '기획',
  stage: dDay == '마감' ? '' : '서류',
  dDay: dDay,
);

class _Repo implements SearchRepository {
  final requests = <({String? q, List<String>? category, int? page})>[];
  final executions = <String>[];
  final saved = <String>[];
  Result<List<PopularKeywordItemModel>> popular = const Ok([]);
  final responses = <Completer<Result<SearchResultPageModel>>>[];

  @override
  Future<Result<SearchResultPageModel>> getSearchResultList({
    String? q,
    List<String>? category,
    int? page,
    int? size,
  }) {
    requests.add((q: q, category: category, page: page));
    final c = Completer<Result<SearchResultPageModel>>();
    responses.add(c);
    return c.future;
  }

  @override
  Future<Result<void>> saveRecentSearchItem(String searchText) async {
    saved.add(searchText);
    return const Ok(null);
  }
  @override
  Future<Result<List<RecentSearchItemModel>>> getRecentSearchItem() async =>
      const Ok([]);
  @override
  Future<Result<void>> deleteRecentSearchItem(int id) async => const Ok(null);
  @override
  Future<Result<List<PopularKeywordItemModel>>> getPopularKeywordList() async =>
      popular;
  @override
  Future<Result<void>> postSearchExecution(String keyword) async {
    executions.add(keyword);
    return const Ok(null);
  }
  @override
  Future<Result<SearchingModel>> getSearchingList(String? q) async =>
      const Ok(SearchingModel(relatedPostings: [], relatedKeywords: []));
}

SearchResultPageModel _page(
  List<JobListItemModel> items,
  int page, {
  bool hasNext = true,
}) => SearchResultPageModel(
  results: items,
  page: page,
  size: 20,
  hasNext: hasNext,
);

void main() {
  test('검색 결과도 리스트와 같은 칩 규칙(발표 없음, 다음 전형 없으면 마감)', () {
    final page = SearchResultListResponseDto.fromJson({
      'postings': [
        {
          'postingId': 1,
          'companyName': '카카오',
          'title': '공고',
          'categoryName': '기획',
          'nextStage': '1차 면접',
          'imageUrl': '',
          'dDay': '발표 확인 중',
        },
        {
          'postingId': 2,
          'companyName': '토스',
          'title': null,
          'categoryName': null,
          'nextStage': null,
          'imageUrl': null,
          'dDay': null,
        },
      ],
      'page': 0,
      'size': 20,
      'hasNext': false,
    }).toModel();
    expect((page.results[0].stage, page.results[0].dDay), ('1차 면접', '확인 중'));
    expect((page.results[1].stage, page.results[1].dDay), ('', '마감'));
  });

  group('검색 결과 상태', () {
    late _Repo repo;
    late ProviderContainer container;
    setUp(() {
      repo = _Repo();
      container = ProviderContainer(
        overrides: [searchRepositoryProvider.overrideWithValue(repo)],
      );
      container.listen(searchProvider, (_, _) {});
    });
    tearDown(() => container.dispose());

    List<int> ids() => container
        .read(searchProvider)
        .searchResultList
        .map((e) => e.id)
        .toList();
    Future<void> tick() => Future<void>.delayed(Duration.zero);

    test('더 불러온 페이지까지 합쳐서 마감 공고는 맨 아래', () async {
      final n = container.read(searchProvider.notifier);
      await n.onSearchSubmit('카카오');
      repo.responses[0].complete(
        Ok(_page([_item(1), _item(2, dDay: '마감')], 0)),
      );
      await tick();
      n.getSearchResultList(hasNextPage: true);
      repo.responses[1].complete(Ok(_page([_item(3)], 1, hasNext: false)));
      await tick();
      expect(ids(), [1, 3, 2]);
    });

    test('칩을 바꾼 뒤 늦게 온 이전 조건의 다음 페이지가 섞이지 않는다', () async {
      final n = container.read(searchProvider.notifier);
      await n.onSearchSubmit('카카오');
      repo.responses[0].complete(Ok(_page([_item(1)], 0)));
      await tick();
      n.getSearchResultList(hasNextPage: true); // 전체 2페이지 요청
      n.updateSelectedChips('기획'); // 바로 칩 변경
      repo.responses[2].complete(Ok(_page([_item(9)], 0)));
      await tick();
      repo.responses[1].complete(Ok(_page([_item(2)], 1)));
      await tick();
      expect(ids(), [9]);
      expect(container.read(searchProvider).searchResultPage, 0);
    });

    test('입력을 지우면 오는 중이던 검색 결과가 되살아나지 않는다', () async {
      final n = container.read(searchProvider.notifier);
      n.onRawInputChanged('카카오');
      await n.onSearchSubmit('카카오');
      n.onRawInputChanged('');
      n.onQueryChanged('');
      repo.responses.single.complete(Ok(_page([_item(1)], 0, hasNext: false)));
      await tick();
      final st = container.read(searchProvider);
      expect(st.storedSearchText, isNull);
      expect(st.section, SearchSection.defaultSection);
      expect(st.searchResultList, isEmpty);
    });

    test('검색어를 고치는 순간 오는 중이던 이전 다음 페이지는 버린다', () async {
      final n = container.read(searchProvider.notifier);
      n.onRawInputChanged('카카오');
      await n.onSearchSubmit('카카오');
      repo.responses[0].complete(Ok(_page([_item(1)], 0)));
      await tick();
      final loading = n.getSearchResultList(hasNextPage: true);
      n.onRawInputChanged('토스');
      repo.responses[1].complete(Ok(_page([_item(2)], 1, hasNext: false)));
      await loading;
      expect(ids(), isNot(contains(2)));
    });

    test('스크롤을 빠르게 내려도 같은 페이지는 한 번만 부른다', () async {
      final n = container.read(searchProvider.notifier);
      await n.onSearchSubmit('신입 채용');
      repo.responses.single.complete(Ok(_page([_item(1)], 0)));
      await tick();
      final first = n.getSearchResultList(hasNextPage: true);
      final second = n.getSearchResultList(hasNextPage: true);
      expect(repo.requests.map((r) => r.page), [0, 1]);
      repo.responses[1].complete(Ok(_page([_item(2)], 1, hasNext: false)));
      await Future.wait([first, second]);
      expect(ids(), [1, 2]);
    });

    test('마지막 페이지 뒤에는 더 부르지 않는다', () async {
      final n = container.read(searchProvider.notifier);
      await n.onSearchSubmit('카카오');
      repo.responses.single.complete(Ok(_page([_item(1)], 0, hasNext: false)));
      await tick();
      await n.getSearchResultList(hasNextPage: true);
      expect(repo.requests.map((r) => r.page), [0]);
    });

    test('다음 페이지만 실패하면 보던 카드는 그대로, 다시 내리면 같은 페이지 재시도', () async {
      final n = container.read(searchProvider.notifier);
      await n.onSearchSubmit('카카오');
      repo.responses[0].complete(Ok(_page([_item(1)], 0)));
      await tick();
      n.getSearchResultList(hasNextPage: true);
      repo.responses[1].complete(Err(Exception('timeout')));
      await tick();
      expect(ids(), [1]);
      expect(
        container.read(searchProvider).searchResultListUiState,
        isA<UiStateSuccess<List<JobListItemModel>>>(),
      );
      n.getSearchResultList(hasNextPage: true);
      expect(repo.requests.map((r) => r.page), [0, 1, 1]);
    });

    test('새 검색을 하면 이전 결과 카드는 바로 사라진다(잘못 눌리지 않게)', () async {
      final n = container.read(searchProvider.notifier);
      await n.onSearchSubmit('카카오');
      repo.responses[0].complete(Ok(_page([_item(1)], 0)));
      await tick();
      await n.onSearchSubmit('토스');
      expect(ids(), isEmpty);
      expect(repo.requests.length, 2);
    });

    test('페이지가 겹쳐 같은 공고가 다시 와도 한 번만', () async {
      final n = container.read(searchProvider.notifier);
      await n.onSearchSubmit('카카오');
      repo.responses[0].complete(Ok(_page([_item(1), _item(2)], 0)));
      await tick();
      n.getSearchResultList(hasNextPage: true);
      repo.responses[1].complete(
        Ok(_page([_item(2), _item(3)], 1, hasNext: false)),
      );
      await tick();
      expect(ids(), [1, 2, 3]);
    });

    test('첫 페이지 실패 후 같은 칩을 다시 누르면 다시 시도한다', () async {
      final n = container.read(searchProvider.notifier);
      await n.onSearchSubmit('카카오');
      repo.responses[0].complete(Err(Exception('offline')));
      await tick();
      n.updateSelectedChips('전체');
      expect(repo.requests.length, 2);
    });

    test('이미 선택된 칩을 다시 누르면 다시 부르지 않는다', () async {
      final n = container.read(searchProvider.notifier);
      await n.onSearchSubmit('카카오');
      final before = repo.requests.length;
      n.updateSelectedChips('전체');
      expect(repo.requests.length, before);
    });
  });

  test('공고 한 건이 깨져 있으면(id 없음) 그 건만 빼고 보여준다', () {
    final page = SearchResultListResponseDto.fromJson({
      'postings': [
        {'postingId': null, 'companyName': '깨진 공고'},
        'not-a-map',
        {
          'postingId': 5,
          'companyName': '카카오',
          'title': '공고',
          'categoryName': '기획',
          'nextStage': '서류',
          'imageUrl': '',
          'dDay': 'D-3',
        },
      ],
      'page': 0,
      'size': 20,
      'hasNext': false,
    }).toModel();
    expect(page.results.map((e) => e.id), [5]);
  });

  testWidgets('카드가 화면을 다 못 채우면 다음 페이지를 한 번 부른다', (t) async {
    var loadMore = 0;
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SearchResultSection(
            searchResultUiState: UiStateSuccess([_item(1), _item(2)]),
            selectedCategories: const {},
            onFilterClick: (_) {},
            searchResultList: [_item(1), _item(2)],
            onCardClick: (_) {},
            onLoadMoreSearchList: () => loadMore++,
          ),
        ),
      ),
    );
    await t.pump();
    await t.pump();
    expect(loadMore, 1);
  });

  testWidgets('검색 결과 화면은 리스트와 같은 새 카드를 쓴다', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SearchResultSection(
            searchResultUiState: UiStateSuccess([_item(1), _item(2)]),
            selectedCategories: const {},
            onFilterClick: (_) {},
            searchResultList: [_item(1), _item(2)],
            onCardClick: (_) {},
            onLoadMoreSearchList: () {},
          ),
        ),
      ),
    );
    expect(find.byType(HapHapListCard), findsNWidgets(2));
    expect(find.byType(HapHapCard), findsNothing);
    expect(find.textContaining('발표'), findsNothing);
  });

  testWidgets('검색 결과 없음 안내', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SearchResultSection(
            searchResultUiState: const UiStateSuccess([]),
            selectedCategories: const {},
            onFilterClick: (_) {},
            searchResultList: const [],
            onCardClick: (_) {},
            onLoadMoreSearchList: () {},
          ),
        ),
      ),
    );
    expect(find.text('검색 결과가 없습니다'), findsOneWidget);
  });
}
