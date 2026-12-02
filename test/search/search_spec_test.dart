import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haphap_ios/core/constants/app_colors.dart';
import 'package:haphap_ios/core/state/ui_state.dart';
import 'package:haphap_ios/core/util/result.dart';
import 'package:haphap_ios/data/local/datasource/impl/local_search_data_source_impl.dart';
import 'package:haphap_ios/data/mapper/search/search_mapper.dart';
import 'package:haphap_ios/data/model/search/popular_keyword_item_model.dart';
import 'package:haphap_ios/data/model/search/range_model.dart';
import 'package:haphap_ios/data/model/search/recent_search_item_model.dart';
import 'package:haphap_ios/data/model/search/related_keyword_item_model.dart';
import 'package:haphap_ios/data/model/search/search_auto_complete_item_model.dart';
import 'package:haphap_ios/data/model/search/search_result_item_model.dart';
import 'package:haphap_ios/data/model/search/searching_model.dart';
import 'package:haphap_ios/data/remote/dto/search/popular_keyword_list_response_dto.dart';
import 'package:haphap_ios/data/remote/dto/search/search_result_list_response_dto.dart';
import 'package:haphap_ios/data/remote/dto/search/searching_list_response_dto.dart';
import 'package:haphap_ios/data/repository/api/search/search_repository.dart';
import 'package:haphap_ios/presentation/search/search_notifier.dart';
import 'package:haphap_ios/presentation/search/search_page.dart';
import 'package:haphap_ios/presentation/search/search_riverpod.dart';
import 'package:haphap_ios/presentation/search/widgets/highlighted_text.dart';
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

  Future<Result<SearchingModel>> Function()? searchingHook;

  @override
  Future<Result<SearchingModel>> getSearchingList(String? q) async =>
      searchingHook != null ? searchingHook!() : searching;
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

    test('검색 도중 다른 검색어로 바꿔도 서버가 처리한 검색은 각각 집계', () async {
      await n.search('카카오', saveRecent: true);
      await n.search('토스', saveRecent: true);
      repo.results[1].complete(const Ok(_empty));
      repo.results[0].complete(const Ok(_empty));
      await Future<void>.delayed(Duration.zero);
      expect(repo.executions, unorderedEquals(['카카오', '토스']));
      // 화면에는 마지막 검색어 결과만.
      expect(c.read(searchProvider).storedSearchText, '토스');
    });

    test('검색 중 칩을 바꿔도 먼저 성공한 쪽에서 한 번만 집계', () async {
      await n.search('카카오', saveRecent: true);
      n.updateSelectedChips('디자인');
      repo.results[1].complete(const Ok(_empty));
      await Future<void>.delayed(Duration.zero);
      expect(repo.executions, ['카카오']);
      repo.results[0].complete(const Ok(_empty));
      await Future<void>.delayed(Duration.zero);
      expect(repo.executions, ['카카오']);
    });

    test('첫 검색이 실패한 뒤 칩으로 다시 불러와 성공하면 한 번 집계', () async {
      await n.search('카카오', saveRecent: true);
      repo.results[0].complete(Err(Exception('timeout')));
      await Future<void>.delayed(Duration.zero);
      expect(repo.executions, isEmpty);
      n.updateSelectedChips('전체');
      repo.results[1].complete(const Ok(_empty));
      await Future<void>.delayed(Duration.zero);
      expect(repo.executions, ['카카오']);
      n.updateSelectedChips('기획');
      repo.results[2].complete(const Ok(_empty));
      await Future<void>.delayed(Duration.zero);
      expect(repo.executions, ['카카오']);
    });

    test('검색 후 다른 글자 입력했다가 원래 글자로 돌아와도 로딩이 멈춰 있지 않다', () async {
      await n.search('카카오', saveRecent: true);
      n.onRawInputChanged('카카오톡');
      n.onRawInputChanged('카카오');
      repo.results.last.complete(const Ok(_empty));
      await Future<void>.delayed(Duration.zero);
      expect(
        c.read(searchProvider).searchResultListUiState,
        isNot(isA<UiStateLoading>()),
      );
      expect(c.read(searchProvider).section, isNot(SearchSection.result));
    });

    test('자동완성: A → B → A에서 늦게 온 첫 A 응답은 버린다', () async {
      final pending = <Completer<Result<SearchingModel>>>[];
      repo.searchingHook = () {
        final cc = Completer<Result<SearchingModel>>();
        pending.add(cc);
        return cc.future;
      };
      SearchingModel kw(String t) => SearchingModel(
        relatedPostings: const [],
        relatedKeywords: [
          RelatedKeywordItemModel(id: 1, text: t, highlights: const []),
        ],
      );
      for (final q in ['A', 'B', 'A']) {
        n.onRawInputChanged(q);
        n.onQueryChanged(q);
      }
      pending[2].complete(Ok(kw('최신')));
      await Future<void>.delayed(Duration.zero);
      pending[0].complete(Ok(kw('옛날')));
      await Future<void>.delayed(Duration.zero);
      expect(c.read(searchProvider).relatedKeywordList.single.text, '최신');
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
              highlights: [RangeModel(start: 0, end: 1)],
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

  test('목록 자체가 깨진 응답은 0건이 아니라 실패(집계·빈 화면 방지)', () {
    expect(
      () => SearchResultListResponseDto.fromJson({
        'postings': null,
        'page': 0,
        'size': 20,
        'hasNext': false,
      }),
      throwsFormatException,
    );
    expect(
      () => PopularKeywordListResponseDto.fromJson({'keywords': {}}),
      throwsFormatException,
    );
  });

  test('강조: 여러 구간 모두, 범위 밖 구간은 무시, 겹치면 합침', () {
    List<(int, int)> n(List<RangeModel> r, int len) => [
      for (final x in HighlightedText.normalize(r, len)) (x.start, x.end),
    ];
    expect(
      n(const [RangeModel(start: 4, end: 7), RangeModel(start: 0, end: 3)], 7),
      [(0, 3), (4, 7)],
    );
    expect(n(const [RangeModel(start: -5, end: 999)], 7), isEmpty);
    expect(
      n(const [RangeModel(start: 0, end: 3), RangeModel(start: 2, end: 5)], 7),
      [(0, 5)],
    );
  });

  test('최근 검색어: 동시에 저장해도 둘 다 남고 나중 것이 위, 최대 5개', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final ds = LocalSearchDataSourceImpl(const FlutterSecureStorage());
    await Future.wait([ds.setSearchKeyword('A'), ds.setSearchKeyword('B')]);
    expect((await ds.getSearchKeyword()).map((e) => e.searchText), ['B', 'A']);
    // 저장과 삭제가 겹쳐도 지운 항목이 되살아나지 않는다.
    final a = (await ds.getSearchKeyword()).last;
    await Future.wait([ds.deleteSearchKeyword(a.id), ds.setSearchKeyword('C')]);
    expect((await ds.getSearchKeyword()).map((e) => e.searchText), ['C', 'B']);
    for (final k in ['D', 'E', 'F', 'G']) {
      await ds.setSearchKeyword(k);
    }
    // 다시 검색하면 맨 위로(같은 id 유지).
    final before = (await ds.getSearchKeyword()).firstWhere(
      (e) => e.searchText == 'D',
    );
    await ds.setSearchKeyword('D');
    final list = await ds.getSearchKeyword();
    expect(list.map((e) => e.searchText), ['D', 'G', 'F', 'E', 'C']);
    expect(list.first.id, before.id);
  });

  test('받은 항목이 전부 깨졌으면 0건이 아니라 실패', () {
    expect(
      () => SearchResultListResponseDto.fromJson({
        'postings': [
          {'postingId': '7'},
        ],
        'page': 0,
        'size': 20,
        'hasNext': false,
      }),
      throwsFormatException,
    );
    expect(
      () => PopularKeywordListResponseDto.fromJson({
        'keywords': [
          {'rank': '1', 'keyword': '카카오'},
        ],
      }),
      throwsFormatException,
    );
    // 정상 빈 목록은 그대로 0건.
    expect(
      PopularKeywordListResponseDto.fromJson({'keywords': []}).keywords,
      isEmpty,
    );
  });

  test('최근 검색어 저장값이 깨져 있어도 읽기·저장이 계속된다', () async {
    for (final broken in [
      '[{"id":1,',
      '{"a":1}',
      '[{"id":"x"},{"id":2,"searchText":"토스","searchedAt":1}]',
    ]) {
      FlutterSecureStorage.setMockInitialValues({'recent_search': broken});
      final ds = LocalSearchDataSourceImpl(const FlutterSecureStorage());
      final before = await ds.getSearchKeyword();
      expect(before.length, broken.contains('토스') ? 1 : 0, reason: broken);
      await ds.setSearchKeyword('카카오');
      final after = await ds.getSearchKeyword();
      expect(after.first.searchText, '카카오', reason: broken);
    }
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
        highlights: const [RangeModel(start: 0, end: 3)],
      );
      const related = [
        RelatedKeywordItemModel(
          id: 1,
          text: '카카오',
          highlights: [RangeModel(start: 0, end: 1)],
        ),
        RelatedKeywordItemModel(
          id: 2,
          text: '카카오 뱅크',
          highlights: [RangeModel(start: 0, end: 1)],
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

    testWidgets('큰 글자(2배)에서도 바로가기 줄이 잘리지 않는다', (t) async {
      await _loadPretendard();
      await t.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 780),
              textScaler: TextScaler.linear(2),
            ),
            child: Scaffold(
              body: SearchingSection(
                searchAutoCompleteList: const [
                  SearchAutoCompleteItemModel(
                    id: 1,
                    imageUrl: '',
                    text: '카카오 아주 긴 공고 이름이 들어가는 경우',
                    highlights: [RangeModel(start: 0, end: 3)],
                  ),
                ],
                relatedKeywordList: const [],
                onAutoCompleteItemClick: (_) {},
                onRelatedItemClick: (_) {},
              ),
            ),
          ),
        ),
      );
      expect(t.takeException(), isNull);
      final row = find
          .ancestor(of: find.text('바로가기'), matching: find.byType(Container))
          .first;
      expect(t.getSize(row).height, greaterThan(44));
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
