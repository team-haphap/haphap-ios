import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../circular_progress_indicator/haphap_loading_ring.dart';

/// Places the refresh indicator between the fixed header and scrolling content.
class HapHapPullRefresh extends StatefulWidget {
  const HapHapPullRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
    this.hasScrollable = true,
  });

  final Future<void> Function() onRefresh;
  final Widget child;

  /// Empty and error views are made scrollable so a pull can retry them.
  final bool hasScrollable;

  @override
  State<HapHapPullRefresh> createState() => _HapHapPullRefreshState();
}

class _HapHapPullRefreshState extends State<HapHapPullRefresh> {
  static const _maxHeight = 90.0;
  static const _spinnerSize = 42.64;

  double _height = 0;
  bool _requestInProgress = false;
  bool _showRefresh = false;

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth != 0 || notification.metrics.axis != Axis.vertical) {
      return false;
    }
    if (notification is ScrollEndNotification && _height > 0 && !_showRefresh) {
      if (_requestInProgress) {
        _setHeight(0);
      } else {
        unawaited(_refresh());
      }
    } else if (!_showRefresh &&
        notification is OverscrollNotification &&
        notification.dragDetails != null &&
        notification.overscroll < 0 &&
        notification.metrics.extentBefore == 0) {
      _setHeight(math.min(_height - notification.overscroll / 2, _maxHeight));
    } else if (!_showRefresh &&
        notification is ScrollUpdateNotification &&
        notification.dragDetails != null &&
        notification.metrics.extentBefore > 0 &&
        _height > 0) {
      _setHeight(0);
    }
    return false;
  }

  void _setHeight(double height) {
    if (_height == height) return;
    setState(() => _height = height);
  }

  Future<void> _refresh() async {
    _requestInProgress = true;
    _showRefresh = true;
    _setHeight(_maxHeight);

    final visible = Future<void>.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      _showRefresh = false;
      _setHeight(0);
    });
    try {
      await Future.wait([visible, Future<void>.sync(widget.onRefresh)]);
    } catch (error) {
      // The page's notifier owns its error state.
      debugPrint('새로고침 실패: $error');
    } finally {
      _requestInProgress = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (_height > 0)
          SizedBox(
            height: _height,
            child: Center(
              child: HapHapLoadingRing(
                size: math.min(_height, _spinnerSize),
                label: '새로고침',
              ),
            ),
          ),
        Expanded(
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context).copyWith(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: ClampingScrollPhysics(),
                ),
                overscroll: false,
              ),
              child: widget.hasScrollable
                  ? widget.child
                  : LayoutBuilder(
                      builder: (context, constraints) => SingleChildScrollView(
                        child: SizedBox(
                          height: constraints.maxHeight,
                          child: widget.child,
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}
