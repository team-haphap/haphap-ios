import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/widgets/image/url_image.dart';

/// The artwork and company logo are supplied by the pass-card API.
class PassCardImage extends StatelessWidget {
  const PassCardImage({
    super.key,
    required this.backgroundUrl,
    required this.logoUrl,
    required this.title,
    required this.onBackgroundLoaded,
    required this.onLogoLoaded,
    required this.compact,
  });

  final String backgroundUrl;
  final String logoUrl;
  final String title;
  final VoidCallback onBackgroundLoaded;
  final VoidCallback onLogoLoaded;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: compact ? 320 / 440 : 296 / 524,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [BoxShadow(color: Color(0x244A8EFF), blurRadius: 6)],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            fit: StackFit.expand,
            children: [
              _CardImageLayer(
                url: backgroundUrl,
                fit: BoxFit.cover,
                onLoaded: onBackgroundLoaded,
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(21, 24, compact ? 85 : 21, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _CardImageLayer(
                      url: logoUrl,
                      height: compact ? 37 : 44,
                      onLoaded: onLogoLoaded,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style:
                          (compact
                                  ? AppTextStyles.bodyBold14
                                  : AppTextStyles.bodyBold18)
                              .copyWith(color: AppColors.primary100),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardImageLayer extends StatefulWidget {
  const _CardImageLayer({
    required this.url,
    required this.onLoaded,
    this.fit = BoxFit.contain,
    this.height,
  });

  final String url;
  final VoidCallback onLoaded;
  final BoxFit fit;
  final double? height;

  @override
  State<_CardImageLayer> createState() => _CardImageLayerState();
}

class _CardImageLayerState extends State<_CardImageLayer> {
  Timer? _timer;
  bool _expired = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 10), () {
      setState(() => _expired = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_expired) return SizedBox(height: widget.height);

    return UrlImage(
      url: widget.url,
      height: widget.height,
      fit: widget.fit,
      crossfade: false,
      placeholderColor: Colors.transparent,
      onSuccess: () {
        if (!mounted || _expired || !(_timer?.isActive ?? false)) return;
        _timer?.cancel();
        widget.onLoaded();
      },
    );
  }
}
