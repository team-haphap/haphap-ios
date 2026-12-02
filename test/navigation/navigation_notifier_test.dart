import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haphap_ios/core/widgets/haphap_nav_bar.dart';
import 'package:haphap_ios/presentation/navigation/navigation_riverpod.dart';

void main() {
  test('등록 탭을 닫으면 들어오기 전 탭으로 돌아간다', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    c.listen(navigationProvider, (_, _) {});
    final n = c.read(navigationProvider.notifier);
    n.setTab(AppNavTab.calendar);
    n.setTab(AppNavTab.register);
    n.leaveRegisterTab();
    expect(c.read(navigationProvider), AppNavTab.calendar);
    // 닫히는 중 한 번 더 눌려도 캘린더에 머문다.
    n.leaveRegisterTab();
    expect(c.read(navigationProvider), AppNavTab.calendar);
    // 기록이 없으면 홈
    n.setTab(AppNavTab.home);
    n.leaveRegisterTab();
    expect(c.read(navigationProvider), AppNavTab.home);
  });
}
