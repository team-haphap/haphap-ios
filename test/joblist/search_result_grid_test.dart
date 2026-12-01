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
import 'package:haphap_ios/data/model/search/search_popular_item_model.dart';
import 'package:haphap_ios/data/model/search/search_result_item_model.dart';
import 'package:haphap_ios/data/model/search/searching_model.dart';
import 'package:haphap_ios/data/remote/dto/search/search_result_list_response_dto.dart';
import 'package:haphap_ios/data/repository/api/search/search_repository.dart';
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
  final requests = <({List<String>? category, int? page})>[];
  final responses = <Completer<Result<SearchResultPageModel>>>[];

  @override
  Future<Result<SearchResultPageModel>> getSearchResultList({
    String? q,
    List<String>? category,
    int? page,
    int? size,
  }) {
    requests.add((category: category, page: page));
    final c = Completer<Result<SearchResultPageModel>>();
    responses.add(c);
    return c.future;
  }

  @override
  Future<Result<void>> saveRecentSearchItem(String searchText) async =>
      const Ok(null);
  @override
  Future<Result<List<RecentSearchItemModel>>> getRecentSearchItem() async =>
      const Ok([]);
  @override
  Future<Result<void>> deleteRecentSearchItem(int id) async => const Ok(null);
  @override
  Future<Result<List<SearchPopularItemModel>>> getPopularList() async =>
      const Ok([]);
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

    test('이미 선택된 칩을 다시 누르면 다시 부르지 않는다', () async {
      final n = container.read(searchProvider.notifier);
      await n.onSearchSubmit('카카오');
      final before = repo.requests.length;
      n.updateSelectedChips('전체');
      expect(repo.requests.length, before);
    });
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
