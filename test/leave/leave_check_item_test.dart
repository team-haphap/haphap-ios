import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haphap_ios/presentation/leave/widgets/leave_check_item.dart';

void main() {
  late TextEditingController controller;

  setUp(() => controller = TextEditingController());
  tearDown(() => controller.dispose());

  Future<void> pumpEtcItem(WidgetTester tester) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LeaveCheckItem(
            text: '기타',
            onCheckedChange: (_) {},
            etcReasonController: controller,
            checked: true,
            isEtc: true,
          ),
        ),
      ),
    );
  }

  testWidgets('150자를 넘게 붙여넣으면 150자까지만 들어간다', (tester) async {
    await pumpEtcItem(tester);

    await tester.enterText(find.byType(TextField), '가' * 200);
    await tester.pump();

    expect(controller.text, '가' * 150);
    expect(find.text('150/150'), findsOneWidget);
  });

  testWidgets('기존 입력 뒤에 붙여넣으면 남은 칸만큼만 들어간다', (tester) async {
    await pumpEtcItem(tester);
    await tester.enterText(find.byType(TextField), '가' * 140);

    await tester.enterText(find.byType(TextField), '${'가' * 140}${'나' * 30}');

    expect(controller.text, '${'가' * 140}${'나' * 10}');
  });

  testWidgets('이미 150자면 더 입력되지 않는다', (tester) async {
    await pumpEtcItem(tester);
    await tester.enterText(find.byType(TextField), '가' * 150);

    await tester.enterText(find.byType(TextField), '${'가' * 150}나');

    expect(controller.text, '가' * 150);
  });

  testWidgets('한글 조합 중에는 자르지 않고 조합이 끝나면 150자로 자른다', (tester) async {
    await pumpEtcItem(tester);
    await tester.enterText(find.byType(TextField), '가' * 150);

    final composingText = '${'가' * 150}ㄴ';
    tester.testTextInput.updateEditingValue(
      TextEditingValue(
        text: composingText,
        selection: TextSelection.collapsed(offset: composingText.length),
        composing: TextRange(start: 150, end: composingText.length),
      ),
    );
    await tester.pump();
    expect(controller.text, composingText);

    final committed = '${'가' * 150}나';
    tester.testTextInput.updateEditingValue(
      TextEditingValue(
        text: committed,
        selection: TextSelection.collapsed(offset: committed.length),
      ),
    );
    await tester.pump();
    expect(controller.text, '가' * 150);
  });

  testWidgets('이모지도 한 글자로 센다', (tester) async {
    await pumpEtcItem(tester);

    await tester.enterText(find.byType(TextField), '😀' * 160);

    expect(controller.text, '😀' * 150);
  });
}
