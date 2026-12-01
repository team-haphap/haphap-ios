import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haphap_ios/core/type/card_type.dart';
import 'package:haphap_ios/core/widgets/card/haphap_card.dart';
import 'package:haphap_ios/data/mapper/home/home_mapper.dart';

void main() {
  test('D-day 칩 정책: 마감 / 예상일 없음 / 일반', () {
    expect(homeCardStage(null, null), (stage: '', dDay: '마감'));
    expect(homeCardStage(null, 'D-2'), (stage: '', dDay: '마감'));
    expect(homeCardStage('서류', null), (stage: '', dDay: ''));
    expect(homeCardStage('서류', 'D-2'), (stage: '서류', dDay: 'D-2'));
    expect(homeCardStage('서류', '확인 중'), (stage: '서류', dDay: '확인 중'));
    // 실제 서버 값: "발표 확인 중"
    expect(homeCardStage('2차 면접', '발표 확인 중'), (stage: '2차 면접', dDay: '확인 중'));
  });

  Future<void> pumpCard(WidgetTester t, String stage, String dDay) =>
      t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 155,
                child: HapHapCard(
                  type: CardType.big,
                  categoryOnImage: true,
                  imageUrl: '',
                  category: '개발/데이터',
                  stage: stage,
                  dDay: dDay,
                  company: '카카오',
                  description: '공고명',
                  onCardClick: () {},
                ),
              ),
            ),
          ),
        ),
      );

  testWidgets('마감 공고는 "마감"만, 예상일 없으면 칩 없음', (t) async {
    await pumpCard(t, '', '마감');
    expect(find.text('마감'), findsOneWidget);
    expect(find.textContaining('발표'), findsNothing);
    await pumpCard(t, '', '');
    expect(find.textContaining('발표'), findsNothing);
  });

  testWidgets('전형명·라벨이 아주 길어도 카드 밖으로 넘치지 않는다', (t) async {
    await pumpCard(t, '직무역량 및 조직적합성 종합 평가 최종 임원 면접', '아주 긴 서버 라벨이 내려온 경우입니다');
    expect(t.takeException(), isNull);
  });

  testWidgets('홈 카드 칩에는 "발표"를 붙이지 않는다', (t) async {
    await pumpCard(t, '2차 실무진 면접전형', '확인 중');
    expect(find.text('2차 실무진 면접전형 '), findsOneWidget);
    expect(find.text('확인 중'), findsOneWidget);
    expect(find.textContaining('발표'), findsNothing);
  });

  testWidgets('홈 가로 목록(IntrinsicHeight) 안에서도 카드가 그려진다', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final d in ['확인 중', 'D-2', '마감'])
                    SizedBox(
                      width: 155,
                      child: HapHapCard(
                        type: CardType.big,
                        categoryOnImage: true,
                        imageUrl: '',
                        category: '기획',
                        stage: d == '마감' ? '' : '서류',
                        dDay: d,
                        company: '카카오',
                        description: '공고',
                        onCardClick: () {},
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    expect(t.takeException(), isNull);
    expect(find.text('카카오'), findsNWidgets(3));
  });
}
