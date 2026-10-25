import 'dart:async';

import 'package:flutter/material.dart';

import 'haphap_toast.dart';
import 'haphap_toast_visuals.dart';
import 'toast_bottom_inset.dart';

/// Android `MainScreen.kt`의 `TOAST_DURATION`(3000ms)에 대응 — 토스트는
/// [HapHapToastVisuals.duration](항상 Indefinite)과 무관하게 항상 이 시간
/// 뒤에 수동으로 닫힌다.
const _toastAutoDismissDelay = Duration(milliseconds: 3000);

/// Material3 `SnackbarHost`의 등장(fade + scale 0.8→1, 150ms)/퇴장(fade, 75ms).
const _toastEnterDuration = Duration(milliseconds: 150);
const _toastExitDuration = Duration(milliseconds: 75);

Timer? _dismissTimer;
var _toastId = 0;

class _ToastEntry {
  const _ToastEntry({
    required this.id,
    required this.visuals,
    required this.bottomInset,
  });

  final int id;
  final HapHapToastVisuals visuals;

  /// 띄우는 순간의 [ToastBottomInset] 높이 (Android `toastDisplayBottomInset`).
  final double bottomInset;
}

final ValueNotifier<_ToastEntry?> _currentToast = ValueNotifier(null);

/// Android `LocalToastTrigger`에 대응 — 어디서든 호출 가능한 HapHap 토스트 트리거.
/// 화면에는 [HapHapToastHost]가 그린다.
void showHapHapToast(HapHapToastVisuals visuals) {
  _dismissTimer?.cancel();
  _currentToast.value = _ToastEntry(
    id: ++_toastId,
    visuals: visuals,
    bottomInset: currentToastBottomInset(),
  );
  _dismissTimer = Timer(_toastAutoDismissDelay, () {
    _currentToast.value = null;
  });
}

/// Android `MainScreen.kt`의 `SnackbarHost`에 대응 — 앱 전체 위에 겹쳐서
/// 화면 맨 아래(시스템 하단 영역 위)에서 20만큼 띄워 토스트를 그린다.
/// 하단 탭 바나 버튼은 피하지 않고, [ToastBottomInset]이 잡은 높이가 20보다
/// 클 때만 그만큼 더 올라간다.
class HapHapToastHost extends StatelessWidget {
  const HapHapToastHost({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final systemBottom = MediaQuery.viewPaddingOf(context).bottom;

    return Stack(
      children: [
        child,
        ValueListenableBuilder<_ToastEntry?>(
          valueListenable: _currentToast,
          builder: (context, entry, _) {
            final inset = entry == null || entry.bottomInset <= 20
                ? 0.0
                : entry.bottomInset;
            return Positioned(
              left: 20,
              right: 20,
              bottom: systemBottom + 20 + inset,
              // Navigator 바깥이라 Material 기본 텍스트 스타일(노란 밑줄)이 없도록 감싼다.
              child: IgnorePointer(
                child: Material(
                  type: MaterialType.transparency,
                  child: AnimatedSwitcher(
                    duration: _toastEnterDuration,
                    reverseDuration: _toastExitDuration,
                    transitionBuilder: (child, animation) {
                      final isEntering = child.key == ValueKey(entry?.id);
                      final fade = FadeTransition(
                        opacity: animation,
                        child: child,
                      );
                      if (!isEntering) return fade;
                      return ScaleTransition(
                        scale: Tween(begin: 0.8, end: 1.0).animate(
                          CurvedAnimation(
                            parent: animation,
                            curve: Curves.fastOutSlowIn,
                          ),
                        ),
                        child: fade,
                      );
                    },
                    child: entry == null
                        ? const SizedBox.shrink()
                        : HapHapToast(
                            key: ValueKey(entry.id),
                            text: entry.visuals.message,
                            isAlarm: entry.visuals.isAlarm,
                          ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
