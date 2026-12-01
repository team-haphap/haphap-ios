import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haphap_ios/core/widgets/chip/haphap_category_chip_list.dart';
import 'package:haphap_ios/domain/entity/home/job_category.dart';
import 'package:haphap_ios/presentation/home/widgets/home_job_filter_bottom_sheet.dart';

void main() {
  Future<Set<JobCategory>?> pickWith(
    WidgetTester t,
    Set<JobCategory> initial,
    Future<void> Function() actions,
  ) async {
    Set<JobCategory>? result;
    var closed = false;
    await t.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (c) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await showHomeJobFilterBottomSheet(
                  c,
                  initial: initial,
                );
                closed = true;
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    await actions();
    await t.pumpAndSettle();
    expect(closed, isTrue);
    return result;
  }

  testWidgets('직군을 여러 개 골라 적용하면 고른 직군을 돌려준다', (t) async {
    final r = await pickWith(t, const {}, () async {
      await t.tap(find.text('기획'));
      await t.pump();
      await t.tap(find.text('디자인'));
      await t.pump();
      await t.tap(find.text('적용하기'));
    });
    expect(r, {JobCategory.planning, JobCategory.design});
  });

  testWidgets('초기화 후 적용하면 전체(빈 선택)', (t) async {
    final r = await pickWith(t, const {JobCategory.hr}, () async {
      await t.tap(find.text('초기화'));
      await t.pump();
      await t.tap(find.text('적용하기'));
    });
    expect(r, isEmpty);
  });

  testWidgets('닫기를 누르면 아무것도 바꾸지 않는다', (t) async {
    final r = await pickWith(t, const {JobCategory.hr}, () async {
      await t.tap(find.text('기획'));
      await t.pump();
      await t.tap(find.bySemanticsLabel('닫기'));
    });
    expect(r, isNull);
  });

  testWidgets('필터 아이콘 배지는 고른 직군 수만큼, 전체면 숨김', (t) async {
    Widget list(int n) => MaterialApp(
      home: Scaffold(
        body: HapHapCategoryChipList(
          selectedCategories: const {},
          onFilterClick: (_) {},
          filterBadgeCount: n,
        ),
      ),
    );
    await t.pumpWidget(list(2));
    expect(find.text('2'), findsOneWidget);
    await t.pumpWidget(list(0));
    expect(find.text('0'), findsNothing);
  });

  testWidgets('작은 화면·큰 글자에서도 시트가 넘치지 않고 적용 버튼을 누를 수 있다', (t) async {
    t.view.physicalSize = const Size(320, 480);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Set<JobCategory>? result;
    await t.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: Builder(
          builder: (c) => Scaffold(
            body: TextButton(
              onPressed: () async => result =
                  await showHomeJobFilterBottomSheet(c, initial: const {}),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    await t.tap(find.text('적용하기'));
    await t.pumpAndSettle();
    expect(result, isEmpty);
  });
}
