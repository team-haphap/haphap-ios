import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haphap_ios/core/state/ui_state.dart';
import 'package:haphap_ios/core/widgets/error/haphap_error_view.dart';
import 'package:haphap_ios/presentation/joblist/widgets/job_posting_grid.dart';
import 'package:haphap_ios/presentation/search/widgets/search_result_section.dart';

const _title = '문제가 발생했어요!';

void main() {
  testWidgets('공고 목록을 못 불러오면 칩은 남기고 에러 처리 뷰', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: JobPostingGrid(
            selectedCategories: const {},
            onFilterClick: (_) {},
            items: null,
            emptyText: '없음',
            onCardClick: (_) {},
            isError: true,
          ),
        ),
      ),
    );
    expect(find.text(_title), findsOneWidget);
    expect(find.text('전체'), findsOneWidget);
  });

  testWidgets('검색 결과 첫 페이지 실패 → 에러 처리 뷰', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SearchResultSection(
            searchResultUiState: const UiStateFailure('offline'),
            selectedCategories: const {},
            onFilterClick: (_) {},
            searchResultList: const [],
            onCardClick: (_) {},
            onLoadMoreSearchList: () {},
          ),
        ),
      ),
    );
    expect(find.text(_title), findsOneWidget);
  });

  testWidgets('좁은 영역(캘린더 아래)에서도 넘치지 않는다', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            height: 150,
            child: HapHapErrorView(center: true),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text(_title), findsOneWidget);
  });
}
