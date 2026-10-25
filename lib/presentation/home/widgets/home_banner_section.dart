import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/extensions/no_ripple_clickable.dart';
import '../../../core/widgets/image/url_image.dart';
import '../../../data/model/home/home_banner_model.dart';

const _autoScrollDelay = Duration(seconds: 3);
const _maxBannerCount = 5;
const _contentPadding = 20.0;
const _pageSpacing = 20.0;
const _bannerAspectRatio = 320 / 198;

/// 무한 스크롤처럼 보이도록 충분히 큰 페이지 수의 중간에서 시작한다.
const _initialPageLoop = 1000;

/// 배너 (Android `HomeBannerSection.kt`에 대응).
class HomeBannerSection extends StatefulWidget {
  const HomeBannerSection({
    super.key,
    required this.bannerList,
    required this.onBannerClick,
  });

  final List<HomeBannerModel> bannerList;
  final ValueChanged<String?> onBannerClick;

  @override
  State<HomeBannerSection> createState() => _HomeBannerSectionState();
}

class _HomeBannerSectionState extends State<HomeBannerSection> {
  PageController? _controller;
  double? _viewportFraction;
  Timer? _timer;
  late int _currentPage = _initialPage;
  bool _isDragging = false;

  List<HomeBannerModel> get _visibleBannerList =>
      widget.bannerList.take(_maxBannerCount).toList();

  int get _initialPage => _visibleBannerList.length * _initialPageLoop;

  void _ensureController(double viewportFraction) {
    if (_controller != null && _viewportFraction == viewportFraction) return;
    final page = _controller?.hasClients == true
        ? _controller!.page?.round() ?? _currentPage
        : _currentPage;
    _controller?.dispose();
    _viewportFraction = viewportFraction;
    _controller = PageController(
      initialPage: page,
      viewportFraction: viewportFraction,
    );
    _startAutoScroll();
  }

  void _startAutoScroll() {
    _timer?.cancel();
    _timer = Timer.periodic(_autoScrollDelay, (_) {
      if (_isDragging || !(_controller?.hasClients ?? false)) return;
      _controller!.animateToPage(
        _currentPage + 1,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void didUpdateWidget(covariant HomeBannerSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.bannerList.length != widget.bannerList.length) {
      _controller?.dispose();
      _controller = null;
      _currentPage = _initialPage;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final banners = _visibleBannerList;
    if (banners.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final itemWidth = width - _contentPadding * 2;
        _ensureController((itemWidth + _pageSpacing) / width);

        return Column(
          children: [
            SizedBox(
              height: itemWidth / _bannerAspectRatio,
              child: NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  // Android는 드래그 중에는 자동 스크롤을 멈추고, 손을 떼면 다시 시작한다.
                  if (notification is ScrollStartNotification &&
                      notification.dragDetails != null) {
                    _isDragging = true;
                    _timer?.cancel();
                  } else if (notification is ScrollEndNotification &&
                      _isDragging) {
                    _isDragging = false;
                    _startAutoScroll();
                  }
                  return false;
                },
                child: PageView.builder(
                  controller: _controller,
                  onPageChanged: (page) => setState(() => _currentPage = page),
                  itemBuilder: (context, page) {
                    final banner = banners[page % banners.length];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: _pageSpacing / 2,
                      ),
                      child: _BannerCard(
                        imageUrl: banner.imageUrl,
                        onBannerClick: () =>
                            widget.onBannerClick(banner.linkUrl),
                      ),
                    );
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < banners.length; i++) ...[
                    if (i > 0) const SizedBox(width: 6),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i == _currentPage % banners.length
                            ? AppColors.sub200
                            : AppColors.gray200,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _BannerCard extends StatelessWidget {
  const _BannerCard({required this.imageUrl, required this.onBannerClick});

  final String imageUrl;
  final VoidCallback onBannerClick;

  @override
  Widget build(BuildContext context) {
    return NoRippleClickable(
      onTap: onBannerClick,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: UrlImage(
          url: imageUrl,
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
