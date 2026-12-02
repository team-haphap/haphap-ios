import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/haphap_nav_bar.dart';
import '../navigation/navigation_riverpod.dart';

/// 마이페이지 하위 화면에서 하단 탭(캘린더·내 상태 등록 등)으로 갈 때 쓴다.
/// 마이페이지와 하위 화면은 탭 위에 쌓인 화면이라, 맨 아래 메인 화면까지
/// 닫은 뒤 탭을 바꾼다.
void goToMainTab(BuildContext context, AppNavTab tab) {
  ProviderScope.containerOf(
    context,
    listen: false,
  ).read(navigationProvider.notifier).setTab(tab);
  Navigator.of(context).popUntil((route) => route.isFirst);
}

/// 같은 화면을 여러 번 눌러도 한 번만 열리도록 막는 push 도우미.
mixin SinglePushMixin<T extends StatefulWidget> on State<T> {
  bool _isPushing = false;

  Future<R?> pushOnce<R>(Widget page) async {
    if (_isPushing) return null;
    _isPushing = true;
    try {
      return await Navigator.of(
        context,
      ).push<R>(MaterialPageRoute(builder: (_) => page));
    } finally {
      _isPushing = false;
    }
  }
}
