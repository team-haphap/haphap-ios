import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:haphap_ios/core/util/result.dart';
import 'package:haphap_ios/core/widgets/card/haphap_list_card.dart';
import 'package:haphap_ios/core/widgets/skeleton/haphap_content_skeletons.dart';
import 'package:haphap_ios/data/mapper/joblist/job_list_mapper.dart';
import 'package:haphap_ios/data/model/joblist/job_list_item_model.dart';
import 'package:haphap_ios/data/remote/dto/joblist/job_list_response_dto.dart';
import 'package:haphap_ios/data/repository/api/joblist/job_list_repository.dart';
import 'package:haphap_ios/presentation/joblist/job_list_page.dart';
import 'package:haphap_ios/presentation/joblist/job_list_riverpod.dart';

Future<void> _loadPretendard() async {
  final loader = FontLoader('Pretendard');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    final bytes = File('assets/fonts/Pretendard-$w.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

JobListItemDto _dto(int id, String? stage, String dDay) => JobListItemDto(
  id: id,
  title: '공고$id',
  companyName: '회사$id',
  category: '개발/데이터',
  nextStage: stage,
  daysUntilNextStage: dDay,
  imageUrl: '',
);

class _FakeRepo implements JobListRepository {
  _FakeRepo(this.items);
  final List<JobListItemModel> items;
  @override
  Future<Result<List<JobListItemModel>>> getJobList(List<String>? c) async =>
      Ok(items);
}

class _ControlledRepo implements JobListRepository {
  final categories = <List<String>?>[];
  final responses = <Completer<Result<List<JobListItemModel>>>>[];

  @override
  Future<Result<List<JobListItemModel>>> getJobList(List<String>? category) {
    categories.add(category == null ? null : List.of(category));
    final c = Completer<Result<List<JobListItemModel>>>();
    responses.add(c);
    return c.future;
  }
}

JobListItemModel _item(int id) => JobListItemModel(
  id: id,
  imageUrl: '',
  company: '회사',
  title: '공고',
  category: '기획',
  stage: '서류',
  dDay: 'D-1',
);

void main() {
  setUpAll(_loadPretendard);

  test('서버 라벨 → 칩: 발표 없이, 다음 전형 없으면 마감, 마감은 맨 아래', () {
    final list = JobListResponseDto(
      postings: [
        _dto(1, null, '마감'),
        _dto(2, '1차 면접', '발표 확인 중'),
        _dto(3, '서류 접수', 'D-1'),
      ],
    ).toModel();
    expect(list.map((e) => e.id), [2, 3, 1]);
    expect((list[0].stage, list[0].dDay), ('1차 면접', '확인 중'));
    expect((list[1].stage, list[1].dDay), ('서류 접수', 'D-1'));
    expect((list[2].stage, list[2].dDay), ('', '마감'));
  });

  testWidgets('첫 공고 조회 중 스켈레톤을 유지하고 응답에 맞는 화면을 표시한다', (t) async {
    final repo = _ControlledRepo();
    await t.pumpWidget(
      ProviderScope(
        overrides: [jobListRepositoryProvider.overrideWithValue(repo)],
        child: const MaterialApp(home: JobListPage()),
      ),
    );
    await t.pump(const Duration(seconds: 2));
    expect(find.byType(HapHapPostingCardSkeleton), findsNWidgets(6));
    expect(find.byType(HapHapListCard), findsNothing);

    repo.responses.single.complete(const Ok([]));
    await t.pumpAndSettle();
    expect(find.byType(HapHapPostingCardSkeleton), findsNothing);
    expect(find.text('해당 카테고리에 등록된 공고가 없습니다'), findsOneWidget);
  });

  testWidgets('공고 리스트 필터는 홈 직군 시트에서 고른 조건으로 한 번 조회한다', (t) async {
    final repo = _ControlledRepo();
    await t.pumpWidget(
      ProviderScope(
        overrides: [jobListRepositoryProvider.overrideWithValue(repo)],
        child: const MaterialApp(home: JobListPage()),
      ),
    );
    await t.pump();
    repo.responses.single.complete(Ok([_item(1)]));
    await t.pumpAndSettle();

    await t.tap(
      find.byWidgetPredicate(
        (widget) =>
            widget is SvgPicture &&
            widget.bytesLoader is SvgAssetLoader &&
            (widget.bytesLoader as SvgAssetLoader).assetName ==
                'assets/icons/common/icn_filter.svg',
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('직군 선택'), findsOneWidget);
    await t.tap(find.text('기획').last);
    await t.tap(find.text('디자인').last);
    await t.tap(find.text('적용하기'));
    await t.pumpAndSettle();

    expect(repo.categories, [
      null,
      ['기획', '디자인'],
    ]);
    repo.responses.last.complete(Ok([_item(2)]));
    await t.pumpAndSettle();
    await t.pump(const Duration(seconds: 3));
  });

  Future<void> pumpCard(
    WidgetTester t,
    String stage,
    String dDay, {
    String company = '카카오',
    String title = '공고명',
  }) => t.pumpWidget(
    MaterialApp(
      theme: ThemeData(fontFamily: 'Pretendard'),
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 155,
            child: HapHapListCard(
              imageUrl: '',
              category: '개발/데이터',
              stage: stage,
              dDay: dDay,
              company: company,
              title: title,
              onCardClick: () {},
            ),
          ),
        ),
      ),
    ),
  );

  testWidgets('디자인 크기 155x148, 칩 유무와 상관없이 같은 높이', (t) async {
    await pumpCard(t, '2차 면접', 'D-8');
    expect(t.getSize(find.byType(HapHapListCard)), const Size(155, 148));
    expect(find.text('2차 면접 '), findsOneWidget);
    expect(find.text('D-8'), findsOneWidget);
    expect(find.textContaining('발표'), findsNothing);
    await pumpCard(t, '', '');
    expect(t.getSize(find.byType(HapHapListCard)), const Size(155, 148));
  });

  testWidgets('마감 공고는 [마감] 칩만', (t) async {
    await pumpCard(t, '', '마감');
    expect(find.text('마감'), findsOneWidget);
    expect(find.textContaining('면접'), findsNothing);
  });

  testWidgets('긴 전형명·회사명·공고명도 카드 밖으로 넘치지 않는다', (t) async {
    await pumpCard(
      t,
      '직무역량 및 조직적합성 종합 평가 최종 임원 면접',
      '확인 중',
      company: '아주아주긴회사이름주식회사코리아그룹',
      title: '공고명공고명공고명공고명공고명공고명공고명',
    );
    expect(t.takeException(), isNull);
    expect(find.text('확인 중'), findsOneWidget);
  });

  testWidgets('리스트 화면: 카드 위치·간격이 디자인과 같다', (t) async {
    t.view.physicalSize = const Size(360, 780);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final items = [
      for (var i = 0; i < 6; i++)
        JobListItemModel(
          id: i,
          imageUrl: '',
          company: '카카오',
          title: '공고명',
          category: '개발/데이터',
          stage: '2차 면접',
          dDay: 'D-$i',
        ),
    ];
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          jobListRepositoryProvider.overrideWithValue(_FakeRepo(items)),
        ],
        child: MaterialApp(
          theme: ThemeData(fontFamily: 'Pretendard'),
          home: const JobListPage(),
        ),
      ),
    );
    await t.pumpAndSettle();
    final cards = find.byType(HapHapListCard);
    // 디자인: 카드 묶음은 검색 영역(62) 아래 64에서 시작, 좌우 20, 간격 10.
    expect(t.getTopLeft(cards.at(0)), const Offset(20, 126));
    expect(t.getTopLeft(cards.at(1)), const Offset(185, 126));
    expect(t.getTopLeft(cards.at(2)), const Offset(20, 284));
  });

  testWidgets('결과 없음: 안내 아이콘 위치가 디자인과 같다', (t) async {
    t.view.physicalSize = const Size(360, 780);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          jobListRepositoryProvider.overrideWithValue(_FakeRepo(const [])),
        ],
        child: MaterialApp(
          theme: ThemeData(fontFamily: 'Pretendard'),
          home: const JobListPage(),
        ),
      ),
    );
    await t.pumpAndSettle();
    final text = find.text('해당 카테고리에 등록된 공고가 없습니다');
    expect(text, findsOneWidget);
    // 디자인 ExceptionState: 상태바 아래 312에서 시작(아이콘 53 + 12 + 문구).
    expect(t.getTopLeft(text).dy, 312 + 53 + 12);
  });

  group('예외 케이스', () {
    late _ControlledRepo repo;
    late ProviderContainer container;
    setUp(() {
      repo = _ControlledRepo();
      container = ProviderContainer(
        overrides: [jobListRepositoryProvider.overrideWithValue(repo)],
      );
      container.listen(jobListProvider, (_, _) {});
    });
    tearDown(() => container.dispose());

    List<int> ids() =>
        container.read(jobListProvider).jobList.map((e) => e.id).toList();

    test('칩을 빠르게 바꿔도 늦게 온 이전 응답이 최신 결과를 덮지 않는다', () async {
      await Future<void>.delayed(Duration.zero);
      repo.responses[0].complete(Ok([_item(0)]));
      await Future<void>.delayed(Duration.zero);
      final n = container.read(jobListProvider.notifier);
      n.updateSelectedChips('기획');
      n.updateSelectedChips('디자인');
      expect(repo.categories.last, ['기획', '디자인']);
      repo.responses[2].complete(Ok([_item(2)]));
      await Future<void>.delayed(Duration.zero);
      repo.responses[1].complete(Ok([_item(1)]));
      await Future<void>.delayed(Duration.zero);
      expect(ids(), [2]);
    });

    test('최신 성공 뒤 이전 요청 실패가 와도 목록 유지', () async {
      await Future<void>.delayed(Duration.zero);
      final n = container.read(jobListProvider.notifier);
      n.updateSelectedChips('기획');
      repo.responses[1].complete(Ok([_item(1)]));
      await Future<void>.delayed(Duration.zero);
      repo.responses[0].complete(Err(Exception('timeout')));
      await Future<void>.delayed(Duration.zero);
      expect(ids(), [1]);
    });

    test('이미 선택된 칩(전체, 하나 남은 칩)을 다시 누르면 다시 부르지 않는다', () async {
      await Future<void>.delayed(Duration.zero);
      final n = container.read(jobListProvider.notifier);
      n.updateSelectedChips('전체');
      expect(repo.categories.length, 1);
      n.updateSelectedChips('기획');
      n.updateSelectedChips('기획');
      expect(repo.categories.length, 2);
    });

    test('불러오기 실패 후 같은 칩을 다시 누르면 다시 시도한다', () async {
      await Future<void>.delayed(Duration.zero);
      repo.responses[0].complete(Err(Exception('offline')));
      await Future<void>.delayed(Duration.zero);
      container.read(jobListProvider.notifier).updateSelectedChips('전체');
      expect(repo.categories.length, 2);
    });

    test('공고 한 건이 깨져 있으면 그 건만 빼고 보여준다', () {
      final list = JobListResponseDto.fromJson({
        'postings': [
          {'id': 'x'},
          {
            'id': 3,
            'title': '공고',
            'companyName': '토스',
            'category': '기획',
            'nextStage': '서류',
            'daysUntilNextStage': 'D-1',
            'imageUrl': '',
          },
        ],
      }).toModel();
      expect(list.map((e) => e.id), [3]);
    });

    test('탭을 떠난 뒤 늦게 온 응답은 무시(크래시 없음)', () async {
      await Future<void>.delayed(Duration.zero);
      container.dispose();
      repo.responses[0].complete(Ok([_item(0)]));
      await Future<void>.delayed(Duration.zero);
    });
  });

  test('서버 문자열 값이 null이어도 그 공고만 빈 값으로 보이고 목록은 뜬다', () {
    final dto = JobListResponseDto.fromJson({
      'postings': [
        {
          'id': 1,
          'title': null,
          'companyName': '기업',
          'category': null,
          'nextStage': '서류 접수',
          'daysUntilNextStage': null,
          'imageUrl': null,
        },
        {
          'id': 2,
          'title': '공고',
          'companyName': '기업',
          'category': '기획',
          'nextStage': null,
          'daysUntilNextStage': null,
          'imageUrl': '',
        },
      ],
    });
    final list = dto.toModel();
    expect(list.map((e) => e.id), [1, 2]);
    // 예상일 없으면 칩 없음(임의 D-day 금지), 다음 전형 없으면 마감.
    expect((list[0].stage, list[0].dDay), ('', ''));
    expect((list[1].stage, list[1].dDay), ('', '마감'));
    expect(JobListResponseDto.fromJson({'postings': null}).toModel(), isEmpty);
  });

  for (final scale in [1.3, 2.0]) {
    testWidgets('글자 배율 $scale: 칩 글자가 칩 밖으로 나가지 않는다', (t) async {
      for (final (stage, dDay) in [('', '마감'), ('2차 면접', '확인 중')]) {
        await t.pumpWidget(
          MaterialApp(
            theme: ThemeData(fontFamily: 'Pretendard'),
            home: MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: Scaffold(
                body: Center(
                  child: SizedBox(
                    width: 155,
                    child: HapHapListCard(
                      imageUrl: '',
                      category: '개발/데이터',
                      stage: stage,
                      dDay: dDay,
                      company: '기업명',
                      title: '공고명',
                      onCardClick: () {},
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        expect(t.takeException(), isNull);
        final label = t.getRect(find.text(dDay));
        final company = t.getRect(find.text('기업명'));
        expect(company.top - label.bottom, greaterThanOrEqualTo(2));
      }
    });
  }

  testWidgets('카드를 연타해도 상세 화면은 한 번만 열린다', (t) async {
    // 상세 화면이 서버 주소를 읽으므로 테스트용 값을 넣는다(실제 요청은 실패해도 됨).
    dotenv.testLoad(fileInput: 'API_BASE_URL=http://localhost');
    final pushed = <Route<dynamic>>[];
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          jobListRepositoryProvider.overrideWithValue(_FakeRepo([_item(7)])),
        ],
        child: MaterialApp(
          navigatorObservers: [_PushObserver(pushed)],
          home: const JobListPage(),
        ),
      ),
    );
    await t.pump();
    await t.pump();
    pushed.clear();
    final card = find.byType(HapHapListCard);
    await t.tap(card);
    await t.tap(card, warnIfMissed: false);
    await t.tap(card, warnIfMissed: false);
    await t.pump();
    expect(pushed.length, 1);
    // 상세 화면의 서버 요청 타이머가 끝나도록 정리.
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 1));
  });
}

class _PushObserver extends NavigatorObserver {
  _PushObserver(this.pushed);
  final List<Route<dynamic>> pushed;
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      pushed.add(route);
}
