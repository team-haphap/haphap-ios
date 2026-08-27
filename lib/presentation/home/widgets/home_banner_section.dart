import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/widgets/image/url_image.dart';
import '../../../domain/entity/home/home_banner_entity.dart';

const _autoScrollDelay = Duration(seconds: 3);
const _maxBannerCount = 5;
const _horizontalPadding = 30.0;
const _pageSpacing = 12.0;
const _bannerHeight = 198.0;

/// Android도 배너 이미지와 무관하게 고정 문구를 오버레이한다(`HomeBannerSection.kt`).
const _bannerTitle = '지원 이후, 보이지 않던\n기다림을 더욱 선명하게';
const _bannerSubtitle = '같은 공고 지원자들의 결과를 확인해보세요!';

/// 배너 (Android `HomeBannerSection.kt`에 대응).
class HomeBannerSection extends StatefulWidget {
  const HomeBannerSection({super.key, required this.banners});

  final List<HomeBannerEntity> banners;

  @override
  State<HomeBannerSection> createState() => _HomeBannerSectionState();
}

class _HomeBannerSectionState extends State<HomeBannerSection> {
  PageController? _controller;
  Timer? _timer;
  int _currentPage = 0;
  bool _isDragging = false;

  int get _bannerCount => widget.banners.length.clamp(0, _maxBannerCount);

  int _indexOf(int page) => ((page % _bannerCount) + _bannerCount) % _bannerCount;

  void _ensureController(double viewportFraction) {
    if (_controller != null) return;
    _controller = PageController(viewportFraction: viewportFraction);
    _startAutoScroll();
  }

  void _startAutoScroll() {
    _timer?.cancel();
    if (_bannerCount <= 1) return;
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
  void dispose() {
    _timer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_bannerCount == 0) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final itemWidth = width - _horizontalPadding * 2;
        final viewportFraction = (itemWidth + _pageSpacing) / width;
        _ensureController(viewportFraction);

        return Column(
          children: [
            SizedBox(
              height: _bannerHeight,
              child: NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  if (notification is ScrollStartNotification &&
                      notification.dragDetails != null) {
                    _isDragging = true;
                  } else if (notification is ScrollEndNotification) {
                    _isDragging = false;
                  }
                  return false;
                },
                child: PageView.builder(
                  controller: _controller,
                  onPageChanged: (page) => setState(() => _currentPage = page),
                  itemBuilder: (context, page) {
                    final index = _indexOf(page);
                    return Padding(
                      padding: const EdgeInsets.only(right: _pageSpacing),
                      child: _BannerCard(
                        imageUrl: widget.banners[index].imageUrl,
                      ),
                    );
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _bannerCount; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i == _indexOf(_currentPage)
                              ? AppColors.sub200
                              : AppColors.gray200,
                        ),
                      ),
                    ),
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
  const _BannerCard({required this.imageUrl});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        children: [
          UrlImage(
            url: imageUrl,
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
          ),
          Positioned(
            left: 16,
            bottom: 14,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _bannerTitle,
                  style: AppTextStyles.bodyBold18.copyWith(
                    color: AppColors.gray800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _bannerSubtitle,
                  style: AppTextStyles.captionSemiBold10.copyWith(
                    color: AppColors.gray400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
