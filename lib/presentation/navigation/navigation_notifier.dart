import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/haphap_nav_bar.dart';

class NavigationNotifier extends AutoDisposeNotifier<AppNavTab> {
  /// 등록 탭으로 들어오기 직전 탭(완료·뒤로 가기 시 돌아갈 곳).
  AppNavTab _beforeRegister = AppNavTab.home;

  @override
  AppNavTab build() => AppNavTab.home;

  void setTab(AppNavTab tab) {
    if (tab == AppNavTab.register && state != AppNavTab.register) {
      _beforeRegister = state;
    }
    state = tab;
  }

  /// 내 상태 등록 탭을 닫고 들어오기 전 탭으로 돌아간다.
  void leaveRegisterTab() {
    final target = _beforeRegister == AppNavTab.register
        ? AppNavTab.home
        : _beforeRegister;
    _beforeRegister = AppNavTab.home;
    state = target;
  }
}
