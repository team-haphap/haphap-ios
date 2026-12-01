import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haphap_ios/core/constants/app_colors.dart';
import 'package:haphap_ios/core/state/ui_state.dart';
import 'package:haphap_ios/core/util/result.dart';
import 'package:haphap_ios/data/mapper/search/search_mapper.dart';
import 'package:haphap_ios/data/model/search/popular_keyword_item_model.dart';
import 'package:haphap_ios/data/model/search/range_model.dart';
import 'package:haphap_ios/data/model/search/recent_search_item_model.dart';
import 'package:haphap_ios/data/model/search/related_keyword_item_model.dart';
import 'package:haphap_ios/data/model/search/search_auto_complete_item_model.dart';
import 'package:haphap_ios/data/model/search/search_result_item_model.dart';
import 'package:haphap_ios/data/model/search/searching_model.dart';
import 'package:haphap_ios/data/remote/dto/search/popular_keyword_list_response_dto.dart';
import 'package:haphap_ios/data/remote/dto/search/searching_list_response_dto.dart';
import 'package:haphap_ios/data/repository/api/search/search_repository.dart';
import 'package:haphap_ios/presentation/search/search_notifier.dart';
import 'package:haphap_ios/presentation/search/search_page.dart';
import 'package:haphap_ios/presentation/search/search_riverpod.dart';
import 'package:haphap_ios/presentation/search/widgets/search_default_section.dart';
import 'package:haphap_ios/presentation/search/widgets/searching_section.dart';

Future<void> _loadPretendard() async {
  final loader = FontLoader('Pretendard');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    final bytes = File('assets/fonts/Pretendard-$w.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

class _Repo implements SearchRepository {
  final queries = <String?>[];
  final results = <Completer<Result<SearchResultPageModel>>>[];
  final executions = <String>[];
  final saved = <String>[];
  Result<List<PopularKeywordItemModel>> popular = const Ok([]);
  Result<SearchingModel> searching = const Ok(
    SearchingModel(relatedPostings: [], relatedKeywords: []),
  );

  @override
  Future<Result<SearchResultPageModel>> getSearchResultList({
    String? q,
    List<String>? category,
    int? page,
    int? size,
  }) {
    queries.add(q);
    final c = Completer<Result<SearchResultPageModel>>();
    results.add(c);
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
  Future<Result<SearchingModel>> getSearchingList(String? q) async => searching;
}

const _empty = SearchResultPageModel(
  results: [],
  page: 0,
  size: 20,
  hasNext: false,
);

List<PopularKeywordItemModel> _popular(int n) => [
  for (var i = 1; i <= n; i++)
    PopularKeywordItemModel(rank: i, keyword: '인기$i'),
];

void main() {
  group('검색 실행 규칙(화면설계서)', () {
    late _Repo repo;
    late ProviderContainer c;
    late SearchNotifier n;
    setUp(() async {
      repo = _Repo();
      c = ProviderContainer(
        overrides: [searchRepositoryProvider.overrideWithValue(repo)],
      );
      c.listen(searchProvider, (_, _) {});
      n = c.read(searchProvider.notifier);
      await Future<void>.delayed(Duration.zero);
    });
    tearDown(() => c.dispose());

    test('앞뒤 공백을 빼고 검색·저장·집계한다(2-1)', () async {
      expect(await n.search('  카카오 뱅크  ', saveRecent: true), isTrue);
      repo.results.last.complete(const Ok(_empty));
      await Future<void>.delayed(Duration.zero);
      expect(repo.queries, ['카카오 뱅크']);
      expect(repo.saved, ['카카오 뱅크']);
      expect(repo.executions, ['카카오 뱅크']);
    });

    test('공백뿐이면 검색·저장·집계 없음(1-5)', () async {
      expect(await n.search('   ', saveRecent: true), isFalse);
      expect(await n.onSearchSubmit(''), isFalse);
      expect(repo.queries, isEmpty);
      expect(repo.saved, isEmpty);
      expect(repo.executions, isEmpty);
    });

    test('같은 검색어 요청이 진행 중이면 처음 것만 실행(1-3)', () async {
      await n.search('카카오', saveRecent: true);
      await n.search('카카오', saveRecent: true);
      await n.search(' 카카오', saveRecent: false);
      expect(repo.queries, ['카카오']);
      repo.results.last.complete(const Ok(_empty));
      await Future<void>.delayed(Duration.zero);
      expect(repo.executions, ['카카오']);
      // 끝난 뒤 다시 검색하면 다시 실행·집계.
      await n.search('카카오', saveRecent: true);
      repo.results.last.complete(const Ok(_empty));
      await Future<void>.delayed(Duration.zero);
      expect(repo.queries, ['카카오', '카카오']);
      expect(repo.executions, ['카카오', '카카오']);
    });

    test('결과 0건도 집계, 네트워크 실패는 집계 안 함(1-3)', () async {
      await n.search('없는말', saveRecent: true);
      repo.results.last.complete(const Ok(_empty));
      await Future<void>.delayed(Duration.zero);
      await n.search('카카오', saveRecent: true);
      repo.results.last.complete(Err(Exception('offline')));
      await Future<void>.delayed(Duration.zero);
      expect(repo.executions, ['없는말']);
      expect(
        c.read(searchProvider).searchResultListUiState,
        isA<UiStateFailure>(),
      );
    });

    test('인기·관련 검색어는 검색·집계하되 최근 검색어에 저장 안 함(3-1)', () async {
      await n.search('인기1', saveRecent: false);
      repo.results.last.complete(const Ok(_empty));
      await Future<void>.delayed(Duration.zero);
      expect(repo.saved, isEmpty);
      expect(repo.executions, ['인기1']);
    });

    test('칩 변경·다음 페이지는 집계하지 않는다', () async {
      await n.search('카카오', saveRecent: true);
      repo.results.last.complete(
        const Ok(
          SearchResultPageModel(results: [], page: 0, size: 20, hasNext: true),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      n.updateSelectedChips('기획');
      repo.results.last.complete(const Ok(_empty));
      await Future<void>.delayed(Duration.zero);
      expect(repo.queries.length, 2);
      expect(repo.executions, ['카카오']);
    });

    test('검색 도중 다른 검색어로 바꾸면 이전 검색은 집계 안 함', () async {
      await n.search('카카오', saveRecent: true);
      await n.search('토스', saveRecent: true);
      repo.results[0].complete(const Ok(_empty));
      repo.results[1].complete(const Ok(_empty));
      await Future<void>.delayed(Duration.zero);
      expect(repo.executions, ['토스']);
    });

    test('입력 중 여부 — 공백만이면 입력 없음', () {
      n.onRawInputChanged('카');
      expect(c.read(searchProvider).hasInput, isTrue);
      n.onRawInputChanged('   ');
      expect(c.read(searchProvider).hasInput, isFalse);
    });

    test('자동완성 실패 시 이전 바로가기·관련 검색어를 비운다(6)', () async {
      repo.searching = const Ok(
        SearchingModel(
          relatedPostings: [],
          relatedKeywords: [
            RelatedKeywordItemModel(
              id: 1,
              text: '카카오',
              highlightLength: RangeModel(start: 0, end: 1),
            ),
          ],
        ),
      );
      n.onRawInputChanged('카');
      n.onQueryChanged('카');
      await Future<void>.delayed(Duration.zero);
      expect(c.read(searchProvider).section, SearchSection.searching);
      repo.searching = Err(Exception('500'));
      n.onRawInputChanged('카카');
      n.onQueryChanged('카카');
      await Future<void>.delayed(Duration.zero);
      expect(c.read(searchProvider).relatedKeywordList, isEmpty);
      expect(c.read(searchProvider).section, SearchSection.defaultSection);
    });
  });

  group('인기 검색어', () {
    test('실패하면 이전 목록 유지(4-2)', () async {
      final repo = _Repo()..popular = Ok(_popular(3));
      final c = ProviderContainer(
        overrides: [searchRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(c.dispose);
      c.listen(searchProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);
      expect(c.read(searchProvider).popularKeywordList.length, 3);
      repo.popular = Err(Exception('500'));
      await c.read(searchProvider.notifier).getPopularKeywordList();
      expect(c.read(searchProvider).popularKeywordList.length, 3);
    });

    test('서버 응답: 순위순, 최대 10개, 빈 검색어·깨진 항목 제외', () {
      final dto = PopularKeywordListResponseDto.fromJson({
        'keywords': [
          for (var i = 12; i >= 1; i--) {'rank': i, 'keyword': '인기$i'},
          {'rank': 13, 'keyword': '  '},
          {'rank': null, 'keyword': '깨짐'},
          'oops',
        ],
      });
      final list = dto.toModel();
      expect(list.length, 10);
      expect(list.first.rank, 1);
      expect(list.last.rank, 10);
      expect(
        PopularKeywordListResponseDto.fromJson({'keywords': null}).toModel(),
        isEmpty,
      );
    });
  });

  test('자동완성 응답: 로고 없음(null) 허용, 바로가기 5개·관련 10개까지', () {
    final model = SearchingListResponseDto.fromJson({
      'relatedPostings': [
        for (var i = 0; i < 7; i++)
          {
            'postingId': i,
            'name': '카카오 공고$i',
            'imageUrl': null,
            'highlightRanges': [
              {'start': 0, 'end': 2},
            ],
          },
        {'postingId': 'x'},
      ],
      'relatedKeywords': [
        for (var i = 0; i < 12; i++)
          {'keywordId': i, 'name': '카카오$i', 'highlightRanges': []},
      ],
    }).toModel();
    expect(model.relatedPostings.length, 5);
    expect(model.relatedPostings.first.imageUrl, '');
    expect(model.relatedKeywords.length, 10);
  });

  group('화면', () {
    Widget host(Widget child) => MaterialApp(
      home: MediaQuery(
        data: const MediaQueryData(size: Size(360, 780)),
        child: Scaffold(body: child),
      ),
    );

    Widget defaultSection({
      List<RecentSearchItemModel> recent = const [],
      List<PopularKeywordItemModel> popular = const [],
      bool showPopular = true,
      ValueChanged<String>? onRecent,
      ValueChanged<String>? onPopular,
    }) => SearchDefaultSection(
      recentSearchUiState: UiStateSuccess(recent),
      recentSearchList: recent,
      popularKeywordList: popular,
      showPopular: showPopular,
      onRecentItemClick: onRecent ?? (_) {},
      onDeleteClick: (_) {},
      onPopularItemClick: onPopular ?? (_) {},
    );

    testWidgets('디자인 위치: 최근 검색어 한 줄 40·간격 8, 인기 검색어 한 줄 36', (t) async {
      await _loadPretendard();
      t.view.physicalSize = const Size(360, 780);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        host(
          defaultSection(
            recent: const [
              RecentSearchItemModel(id: 1, keyword: '최근1', date: '01.22'),
              RecentSearchItemModel(id: 2, keyword: '최근2', date: '01.22'),
              RecentSearchItemModel(id: 3, keyword: '최근3', date: '01.22'),
            ],
            popular: _popular(10),
          ),
        ),
      );
      // 디자인(검색창 아래 기준): 제목 12, 줄 37·85·133, 인기 섹션 185.
      double y(String text) => t.getTopLeft(find.text(text)).dy;
      expect(y('최근 검색어'), 12);
      final r1 = find
          .ancestor(of: find.text('최근1'), matching: find.byType(Container))
          .first;
      expect(t.getTopLeft(r1).dy, 37);
      expect(t.getSize(r1).height, closeTo(40, 0.5));
      final r3 = find
          .ancestor(of: find.text('최근3'), matching: find.byType(Container))
          .first;
      expect(t.getTopLeft(r3).dy, 133);
      expect(y('인기 실시간 검색어'), closeTo(185 + 12, 0.5));
      expect(y('인기1'), closeTo(185 + 37 + 8, 0.5));
      expect(y('인기2') - y('인기1'), closeTo(36, 0.5));
    });

    testWidgets('인기 순위 색: 1~3위 파랑, 4위부터 회색', (t) async {
      await t.pumpWidget(host(defaultSection(popular: _popular(5))));
      Color color(String s) => t.widget<Text>(find.text(s)).style!.color!;
      expect(color('1'), AppColors.primary500);
      expect(color('3'), AppColors.primary500);
      expect(color('4'), AppColors.gray400);
      expect(color('인기1'), AppColors.gray700);
      expect(color('인기4'), AppColors.gray600);
    });

    testWidgets('최근 검색어 없음 안내, 입력 중에는 인기 검색어 숨김', (t) async {
      await t.pumpWidget(
        host(defaultSection(popular: _popular(2), showPopular: false)),
      );
      expect(find.text('최근 검색어가 없습니다'), findsOneWidget);
      expect(find.text('인기 실시간 검색어'), findsNothing);
      expect(find.text('인기1'), findsNothing);
    });

    testWidgets('공고 바로가기 한 줄 44·간격 8, 없으면 관련 검색어만', (t) async {
      await _loadPretendard();
      SearchAutoCompleteItemModel post(int id) => SearchAutoCompleteItemModel(
        id: id,
        imageUrl: '',
        text: '카카오 공고$id',
        highlightLength: const RangeModel(start: 0, end: 3),
      );
      const related = [
        RelatedKeywordItemModel(
          id: 1,
          text: '카카오',
          highlightLength: RangeModel(start: 0, end: 1),
        ),
        RelatedKeywordItemModel(
          id: 2,
          text: '카카오 뱅크',
          highlightLength: RangeModel(start: 0, end: 1),
        ),
      ];
      await t.pumpWidget(
        host(
          SearchingSection(
            searchAutoCompleteList: [post(1), post(2)],
            relatedKeywordList: related,
            onAutoCompleteItemClick: (_) {},
            onRelatedItemClick: (_) {},
          ),
        ),
      );
      double y(String s) => t.getTopLeft(find.text(s)).dy;
      final row = find
          .ancestor(
            of: find.text('바로가기').first,
            matching: find.byType(Container),
          )
          .first;
      expect(t.getTopLeft(row).dy, 12);
      expect(t.getSize(row).height, closeTo(44, 0.5));
      // 디자인: 관련 검색어 섹션 120(+제목 12).
      expect(y('관련 검색어'), closeTo(120 + 12, 0.5));

      await t.pumpWidget(
        host(
          SearchingSection(
            searchAutoCompleteList: const [],
            relatedKeywordList: related,
            onAutoCompleteItemClick: (_) {},
            onRelatedItemClick: (_) {},
          ),
        ),
      );
      expect(find.text('바로가기'), findsNothing);
      expect(y('관련 검색어'), 12);
    });

    testWidgets('검색 화면: 플레이스홀더 없음, 인기 검색어 누르면 검색(저장 안 함)', (t) async {
      final repo = _Repo()..popular = Ok(_popular(3));
      await t.pumpWidget(
        ProviderScope(
          overrides: [searchRepositoryProvider.overrideWithValue(repo)],
          child: const MaterialApp(home: SearchPage()),
        ),
      );
      await t.pump();
      await t.pump();
      expect(find.text('공고명을 검색해보세요!'), findsNothing);
      expect(find.text('인기 실시간 검색어'), findsOneWidget);

      await t.tap(find.text('인기2'));
      await t.pump();
      expect(repo.queries, ['인기2']);
      expect(repo.saved, isEmpty);
      // 고른 검색어가 검색창에 들어간다.
      expect(
        t.widget<EditableText>(find.byType(EditableText)).controller.text,
        '인기2',
      );
      repo.results.last.complete(const Ok(_empty));
      await t.pump();
      expect(repo.executions, ['인기2']);
      expect(find.text('검색 결과가 없습니다'), findsOneWidget);
      await t.pump(const Duration(seconds: 1));
    });
  });
}
