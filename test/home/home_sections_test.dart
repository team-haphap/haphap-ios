import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haphap_ios/core/widgets/button/haphap_basic_button.dart';
import 'package:haphap_ios/core/widgets/circular_progress_indicator/haphap_circular_progress_indicator.dart';
import 'package:haphap_ios/domain/entity/home/job_category.dart';
import 'package:haphap_ios/presentation/home/widgets/home_my_application_section.dart';
import 'package:haphap_ios/presentation/home/widgets/home_popular_job_section.dart';

Widget popular({
  bool loading = false,
  bool error = false,
  Set<JobCategory> categories = const {},
  VoidCallback? retry,
}) => MaterialApp(
  home: Scaffold(
    body: HomePopularJobSection(
      isLoading: loading,
      hasError: error,
      onRetry: retry ?? () {},
      popularJobCardList: const [],
      selectedCategories: categories,
      onFilterClick: (_) {},
      onPopularCardClick: (_) {},
    ),
  ),
);

void main() {
  testWidgets('empty applications hide entire section and more action', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HomeMyApplicationSection(
          myApplicationCardList: const [],
          onListCardClick: (_) {},
          onMoreClick: () {},
        ),
      ),
    );
    expect(find.text('내 지원을 확인해보세요'), findsNothing);
    expect(find.text('전체보기'), findsNothing);
  });

  testWidgets('loading does not flash an empty result', (tester) async {
    await tester.pumpWidget(popular(loading: true));
    expect(find.byType(HapHapCircularProgressIndicator), findsOneWidget);
    expect(find.text('최근 결과가 올라온 공고가 없습니다'), findsNothing);
  });

  testWidgets('error offers working retry and hides empty result', (
    tester,
  ) async {
    var retried = false;
    await tester.pumpWidget(popular(error: true, retry: () => retried = true));
    expect(find.text('공고를 불러오지 못했어요'), findsOneWidget);
    expect(find.text('최근 결과가 올라온 공고가 없습니다'), findsNothing);
    expect(find.byType(HapHapBasicButton), findsOneWidget);
    await tester.tap(find.text('다시 시도'));
    expect(retried, isTrue);
  });

  testWidgets('category and all-category empty messages are distinct', (
    tester,
  ) async {
    await tester.pumpWidget(popular());
    expect(find.text('최근 결과가 올라온 공고가 없습니다'), findsOneWidget);
    await tester.pumpWidget(popular(categories: {JobCategory.planning}));
    expect(find.text('선택한 카테고리의 공고가 없습니다'), findsOneWidget);
    expect(find.text('최근 결과가 올라온 공고가 없습니다'), findsNothing);
  });
}
