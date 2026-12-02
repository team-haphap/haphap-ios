import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';

/// URL을 통해 이미지를 비동기로 로드하여 표시한다 (Android `UrlImage.kt`에 대응).
/// URL이 비어있거나 로딩 중이거나 로드에 실패하면 [placeholderAsset]을,
/// 없으면 회색(gray50) placeholder를 보여준다.
///
/// @param crossfade 로드가 끝나면 Coil `crossfade(true)`처럼 서서히 나타난다.
/// @param onSuccess 이미지 로드에 성공했을 때 실행할 콜백
class UrlImage extends StatelessWidget {
  const UrlImage({
    super.key,
    this.url = '',
    this.fit = BoxFit.contain,
    this.width,
    this.height,
    this.placeholderAsset,
    this.placeholderColor = AppColors.gray50,
    this.crossfade = true,
    this.onSuccess,
  });

  final String url;
  final BoxFit fit;
  final double? width;
  final double? height;
  final String? placeholderAsset;
  final Color placeholderColor;
  final bool crossfade;
  final VoidCallback? onSuccess;

  @override
  Widget build(BuildContext context) {
    if (url.trim().isEmpty) return _placeholder();

    return Image.network(
      url,
      fit: fit,
      width: width,
      height: height,
      errorBuilder: (context, error, stackTrace) => _placeholder(),
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (frame == 0 || (wasSynchronouslyLoaded && frame != null)) {
          if (onSuccess != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) => onSuccess!());
          }
        }
        if (!crossfade || wasSynchronouslyLoaded) return child;
        return AnimatedOpacity(
          opacity: frame == null ? 0 : 1,
          duration: _crossfadeDuration,
          curve: Curves.easeOut,
          child: child,
        );
      },
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return _placeholder();
      },
    );
  }

  Widget _placeholder() {
    final asset = placeholderAsset;
    if (asset != null) {
      return Image.asset(asset, fit: fit, width: width, height: height);
    }
    return ColoredBox(
      color: placeholderColor,
      child: SizedBox(width: width, height: height),
    );
  }
}

/// Coil `crossfade(true)` 기본 지속시간.
const _crossfadeDuration = Duration(milliseconds: 200);
