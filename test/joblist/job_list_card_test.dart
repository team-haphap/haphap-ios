import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haphap_ios/core/util/result.dart';
import 'package:haphap_ios/core/widgets/card/haphap_list_card.dart';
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
}
