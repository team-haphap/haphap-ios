import 'package:flutter/material.dart';

/// Android `Modifier.toastBottomInset()`에 대응 — 하단 고정 요소(CTA 버튼 등)를
/// 감싸면 그 높이만큼 토스트가 위로 떠서 버튼을 가리지 않는다.
///
/// Android는 화면이 RESUMED일 때만 값을 쓰고 PAUSE되면 0으로 되돌린다.
/// 여기서는 토스트를 띄우는 순간 현재(맨 위) 화면에 있는 것만 골라 쓴다.
class ToastBottomInset extends StatefulWidget {
  const ToastBottomInset({super.key, required this.child});

  final Widget child;

  @override
  State<ToastBottomInset> createState() => _ToastBottomInsetState();
}

final _insets = <_ToastBottomInsetState>{};

/// 현재 보이는 화면의 [ToastBottomInset] 높이. 없으면 0.
double currentToastBottomInset() {
  for (final state in _insets) {
    if (!state.mounted) continue;
    if (!(ModalRoute.of(state.context)?.isCurrent ?? true)) continue;
    final size = state.context.size;
    if (size != null) return size.height;
  }
  return 0;
}

class _ToastBottomInsetState extends State<ToastBottomInset> {
  @override
  void initState() {
    super.initState();
    _insets.add(this);
  }

  @override
  void dispose() {
    _insets.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
