import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haphap_ios/core/widgets/circular_progress_indicator/haphap_circular_progress_indicator.dart';
import 'package:haphap_ios/domain/entity/home/job_category.dart';
import 'package:haphap_ios/presentation/home/widgets/home_my_application_section.dart';
import 'package:haphap_ios/presentation/home/widgets/home_popular_job_section.dart';

Widget popular({
  bool loading = false,
  bool error = false,
  Set<JobCategory> categories = const {},
}) => MaterialApp(
  home: Scaffold(
    body: HomePopularJobSection(
      isLoading: loading,
      hasError: error,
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

  testWidgets('error shows network error view and hides empty result', (
    tester,
  ) async {
    await tester.pumpWidget(popular(error: true));
    expect(find.text('네트워크 연결을 확인해주세요'), findsOneWidget);
    expect(find.text('최근 결과가 올라온 공고가 없습니다'), findsNothing);
  });

  testWidgets('category and all-category empty messages are distinct', (
    tester,
  ) async {
    await tester.pumpWidget(popular());
    expect(find.text('최근 결과가 올라온 공고가 없습니다'), findsOneWidget);
    await tester.pumpWidget(popular(categories: {JobCategory.planning}));
    expect(find.text('카테고리에 해당하는 공고가 없어요'), findsOneWidget);
    expect(find.text('최근 결과가 올라온 공고가 없습니다'), findsNothing);
  });
}
