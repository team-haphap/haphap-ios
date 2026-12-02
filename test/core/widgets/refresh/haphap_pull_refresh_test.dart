import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:haphap_ios/core/widgets/refresh/haphap_pull_refresh.dart';

void main() {
  testWidgets('짧은 목록을 당기는 동안 표시하고 손을 떼면 한 번 갱신한다', (tester) async {
    var refreshes = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              const Text('고정 헤더'),
              Expanded(
                child: HapHapPullRefresh(
                  onRefresh: () async => refreshes++,
                  child: ListView(children: const [Text('첫 항목')]),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    final headerY = tester.getTopLeft(find.text('고정 헤더')).dy;
    final itemY = tester.getTopLeft(find.text('첫 항목')).dy;
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(ListView)),
    );
    await gesture.moveBy(const Offset(0, 200));
    await tester.pump(const Duration(milliseconds: 1200));

    expect(find.byType(SvgPicture), findsOneWidget);
    expect(tester.getTopLeft(find.text('고정 헤더')).dy, headerY);
    expect(tester.getTopLeft(find.text('첫 항목')).dy, itemY + 90);
    expect(refreshes, 0);

    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 999));
    expect(refreshes, 1);
    expect(find.byType(SvgPicture), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1));
    expect(find.byType(SvgPicture), findsNothing);
    expect(tester.getTopLeft(find.text('첫 항목')).dy, itemY);
  });

  testWidgets('스크롤이 없는 오류 화면에서도 재시도하고 1초 뒤 표시를 닫는다', (tester) async {
    var refreshes = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HapHapPullRefresh(
            hasScrollable: false,
            onRefresh: () async {
              refreshes++;
              throw StateError('offline');
            },
            child: const Center(child: Text('오류 안내')),
          ),
        ),
      ),
    );
    await tester.drag(find.text('오류 안내'), const Offset(0, 120));
    await tester.pump();
    expect(refreshes, 1);
    expect(find.byType(SvgPicture), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(SvgPicture), findsNothing);
    expect(find.text('오류 안내'), findsOneWidget);
  });
}
