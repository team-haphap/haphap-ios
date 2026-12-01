import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haphap_ios/presentation/jobdetail/type/job_step_status.dart';
import 'package:haphap_ios/core/type/card_type.dart';
import 'package:haphap_ios/core/util/keep_words.dart';
import 'package:haphap_ios/core/widgets/card/haphap_card.dart';
import 'package:haphap_ios/data/model/detail/job_step_model.dart';
import 'package:haphap_ios/presentation/jobdetail/type/job_step_report_type.dart';
import 'package:haphap_ios/presentation/jobdetail/widgets/job_stage_step_row.dart';
import 'package:haphap_ios/presentation/jobdetail/widgets/job_step_report_item.dart';
import 'package:haphap_ios/data/model/register/register_dropdown_item_model.dart';
import 'package:haphap_ios/data/model/register/register_process_model.dart';
import 'package:haphap_ios/presentation/register/register_ui_state.dart';
import 'package:haphap_ios/presentation/register/sections/register_first_section.dart';

Widget wrap(double w, Widget c) => MaterialApp(
  home: Scaffold(
    body: Center(
      child: SizedBox(width: w, child: c),
    ),
  ),
);

void main() {
  const long = '레퍼런스체크 및 처우협의 (최종 임원 면접)';
  testWidgets('card chips', (t) async {
    await t.pumpWidget(
      wrap(
        155,
        HapHapCard(
          type: CardType.small,
          imageUrl: '',
          category: '개발·데이터 엔지니어링 플랫폼 인프라',
          stage: long,
          dDay: 'D-12',
          company: '카카오',
          description: 'desc',
          onCardClick: () {},
        ),
      ),
    );
    expect(t.takeException(), isNull);
    expect(find.textContaining('D', findRichText: true), findsWidgets);
    // 말줄임 없이 줄바꿈된다(QA 시트 '긴 전형명 두 줄 처리', Android와 같음).
    final chipText = find.textContaining(
      keepWords('$long 발표'),
      findRichText: true,
    );
    final stage = t.renderObject<RenderParagraph>(chipText);
    expect(stage.didExceedMaxLines, isFalse);
    expect(t.getSize(chipText).height, greaterThan(14));
  });
  testWidgets('report item', (t) async {
    await t.pumpWidget(
      wrap(
        375,
        JobStepReportItem(
          time: '10:30',
          nickName: '익명의오리',
          result: JobStepReportType.pass,
          stage: long,
        ),
      ),
    );
    expect(t.takeException(), isNull);
    final chip = t.renderObject<RenderParagraph>(find.text(keepWords(long)));
    expect(chip.didExceedMaxLines, isFalse);
    // 칩 폭을 제한해 '익명의오리이(가)…' 문장 폭이 확보된다.
    expect(
      t.getSize(find.text(keepWords(long))).width,
      lessThanOrEqualTo(375 * 110 / 320),
    );
  });
  testWidgets('stage row', (t) async {
    await t.pumpWidget(
      wrap(
        375,
        JobStageStepRow(
          steps: [
            for (var i = 1; i <= 6; i++)
              JobStepModel(
                stageId: i,
                number: i,
                stageName: long,
                status: JobStepStatus.values[i % 3],
              ),
          ],
        ),
      ),
    );
    expect(t.takeException(), isNull);
  });
  testWidgets('register stage buttons fit two lines on a 320pt screen', (
    t,
  ) async {
    const announce = RegisterDropDownItemModel(id: 1, text: '카카오 공채');
    await t.pumpWidget(
      wrap(
        320,
        SingleChildScrollView(
          child: RegisterFirstSection(
            announceList: const [announce],
            selectedAnnounce: announce,
            onAnnounceSelected: (_) {},
            processList: const [
              RegisterProcessModel(id: 1, text: '서류'),
              RegisterProcessModel(id: 2, text: '인적성검사최종'),
              RegisterProcessModel(id: 3, text: '1차면접'),
            ],
            processListUiState: const RegisterUiStateSuccess(),
            selectedProcessId: null,
            onProcessSelected: (_) {},
          ),
        ),
      ),
    );
    expect(t.takeException(), isNull);
    final text = t.renderObject<RenderParagraph>(find.text('인적성검사최종'));
    // 2줄로 다 그려지고 말줄임(넘침)되지 않아야 한다.
    expect(text.didExceedMaxLines, isFalse);
    final short = t.getSize(
      find.ancestor(of: find.text('서류'), matching: find.byType(Expanded)).first,
    );
    final long = t.getSize(
      find
          .ancestor(of: find.text('인적성검사최종'), matching: find.byType(Expanded))
          .first,
    );
    expect(short.height, long.height);
  });
}
